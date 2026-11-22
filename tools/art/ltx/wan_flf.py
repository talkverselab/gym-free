# -*- coding: utf-8 -*-
"""PC ComfyUI(Wan 2.2 I2V A14B fp8 + lightx2v 4스텝)로 시작·끝 그림 사이 영상 생성.
서버·터널은 HANDOFF.md '2026-11-08 오픈소스 영상 모델 시험' 절.
  python3 tools/wan_flf.py --start a.jpg --end b.jpg --prompt p.txt --w 1280 --h 720 --frames 81 --out x.mp4
라이브러리: from wan_flf import render; render(start, end, text, w, h, frames, out, seed=None)
"""
import argparse, json, os, random, time, urllib.request, uuid
B = os.environ.get('COMFY_URL', 'http://127.0.0.1:8188')
NEG = ('blurry, distorted letters, misspelled text, extra characters, extra eyes, deformed, camera movement, zoom, '
       'ball in water, subtitles, watermark, low quality')


def _upload(p):
    bd = uuid.uuid4().hex; data = open(p, 'rb').read(); name = os.path.basename(p)
    body = (f'--{bd}\r\nContent-Disposition: form-data; name="image"; filename="{name}"\r\nContent-Type: image/jpeg\r\n\r\n').encode() + data + \
           f'\r\n--{bd}\r\nContent-Disposition: form-data; name="overwrite"\r\n\r\ntrue\r\n--{bd}--\r\n'.encode()
    r = urllib.request.Request(B + '/upload/image', data=body, headers={'Content-Type': 'multipart/form-data; boundary=' + bd})
    return json.load(urllib.request.urlopen(r))['name']


def _post(path, obj):
    r = urllib.request.Request(B + path, data=json.dumps(obj).encode(), headers={'Content-Type': 'application/json'})
    return json.load(urllib.request.urlopen(r))


def graph(si, ei, text, w, h, frames, seed, fps=16, steps=4, lora=True, neg=NEG):
    half = steps // 2
    g = {
     '1': {'class_type': 'UNETLoader', 'inputs': {'unet_name': 'wan2.2_i2v_high_noise_14B_fp8_scaled.safetensors', 'weight_dtype': 'default'}},
     '2': {'class_type': 'UNETLoader', 'inputs': {'unet_name': 'wan2.2_i2v_low_noise_14B_fp8_scaled.safetensors', 'weight_dtype': 'default'}},
     '7': {'class_type': 'CLIPLoader', 'inputs': {'clip_name': 'umt5_xxl_fp8_e4m3fn_scaled.safetensors', 'type': 'wan'}},
     '8': {'class_type': 'VAELoader', 'inputs': {'vae_name': 'wan_2.1_vae.safetensors'}},
     '9': {'class_type': 'CLIPTextEncode', 'inputs': {'text': text, 'clip': ['7', 0]}},
     '10': {'class_type': 'CLIPTextEncode', 'inputs': {'text': neg, 'clip': ['7', 0]}},
     '11': {'class_type': 'LoadImage', 'inputs': {'image': si}},
     '12': {'class_type': 'LoadImage', 'inputs': {'image': ei}},
     '13': {'class_type': 'WanFirstLastFrameToVideo', 'inputs': {'positive': ['9', 0], 'negative': ['10', 0], 'vae': ['8', 0],
            'width': w, 'height': h, 'length': frames, 'batch_size': 1, 'start_image': ['11', 0], 'end_image': ['12', 0]}},
     '16': {'class_type': 'VAEDecode', 'inputs': {'samples': ['15', 0], 'vae': ['8', 0]}},
     '17': {'class_type': 'CreateVideo', 'inputs': {'images': ['16', 0], 'fps': fps}},
     '18': {'class_type': 'SaveVideo', 'inputs': {'video': ['17', 0], 'filename_prefix': 'wan/flf', 'format': 'mp4', 'codec': 'h264'}},
    }
    hi_m, lo_m = ['1', 0], ['2', 0]
    if ei is None:   # 시작 그림만(i2v)
        del g['12']; del g['13']['inputs']['end_image']
    if lora:
        g['3'] = {'class_type': 'LoraLoaderModelOnly', 'inputs': {'model': ['1', 0], 'lora_name': 'wan2.2_i2v_lightx2v_4steps_lora_v1_high_noise.safetensors', 'strength_model': 1.0}}
        g['4'] = {'class_type': 'LoraLoaderModelOnly', 'inputs': {'model': ['2', 0], 'lora_name': 'wan2.2_i2v_lightx2v_4steps_lora_v1_low_noise.safetensors', 'strength_model': 1.0}}
        hi_m, lo_m = ['3', 0], ['4', 0]
    g['5'] = {'class_type': 'ModelSamplingSD3', 'inputs': {'model': hi_m, 'shift': 5.0}}
    g['6'] = {'class_type': 'ModelSamplingSD3', 'inputs': {'model': lo_m, 'shift': 5.0}}
    common = {'steps': steps, 'cfg': 1.0 if lora else 3.5, 'sampler_name': 'euler', 'scheduler': 'simple', 'positive': ['13', 0], 'negative': ['13', 1]}
    g['14'] = {'class_type': 'KSamplerAdvanced', 'inputs': dict(common, model=['5', 0], add_noise='enable', noise_seed=seed, latent_image=['13', 2],
               start_at_step=0, end_at_step=half, return_with_leftover_noise='enable')}
    g['15'] = {'class_type': 'KSamplerAdvanced', 'inputs': dict(common, model=['6', 0], add_noise='disable', noise_seed=seed, latent_image=['14', 0],
               start_at_step=half, end_at_step=10000, return_with_leftover_noise='disable')}
    return g


def render(start, end, text, w, h, frames, out, seed=None, steps=4, lora=True, log=print):
    assert (frames - 1) % 4 == 0, 'frames 는 4k+1 (41, 49, 81 …)'
    assert w % 16 == 0 and h % 16 == 0, 'w, h 는 16의 배수'
    seed = seed if seed is not None else random.randint(1, 2**31)
    pid = _post('/prompt', {'prompt': graph(_upload(start), _upload(end) if end else None, text, w, h, frames, seed, steps=steps, lora=lora),
                            'client_id': uuid.uuid4().hex})['prompt_id']
    log('제출 %s seed %d %dx%d %df' % (pid, seed, w, h, frames)); t0 = time.time()
    while True:
        time.sleep(10)
        try:
            hist = json.load(urllib.request.urlopen(B + '/history/' + pid, timeout=30))
        except Exception as e:  # PC 가 잠깐 응답 없을 때
            log('대기 중 연결 오류: %s' % e); time.sleep(20); continue
        if pid not in hist:
            continue
        st = hist[pid].get('status', {})
        if st.get('status_str') == 'error':
            raise RuntimeError(json.dumps(st.get('messages', [])[-1:], ensure_ascii=False)[:1500])
        for node in hist[pid]['outputs'].values():
            for k in ('images', 'videos', 'gifs'):
                for f in node.get(k, []):
                    q = 'filename=%s&subfolder=%s&type=%s' % (f['filename'], f.get('subfolder', ''), f.get('type', 'output'))
                    os.makedirs(os.path.dirname(out) or '.', exist_ok=True)
                    open(out, 'wb').write(urllib.request.urlopen(B + '/view?' + q).read())
                    log('완료 %.0f초 → %s' % (time.time() - t0, out))
                    return seed
        raise RuntimeError('출력 없음')


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--start', required=True); ap.add_argument('--end', required=True)
    ap.add_argument('--prompt', required=True); ap.add_argument('--out', required=True)
    ap.add_argument('--w', type=int, default=832); ap.add_argument('--h', type=int, default=560)
    ap.add_argument('--frames', type=int, default=81); ap.add_argument('--steps', type=int, default=4)
    ap.add_argument('--seed', type=int, default=None); ap.add_argument('--nolora', action='store_true')
    a = ap.parse_args()
    text = open(a.prompt, encoding='utf-8').read().split('\nAudio:')[0].strip()
    render(a.start, a.end, text, a.w, a.h, a.frames, a.out, a.seed, a.steps, not a.nolora)
