# -*- coding: utf-8 -*-
"""PC ComfyUI(LTX-2.5 22B distilled int8, 8스텝)로 시작·끝 그림 사이 영상(소리 포함) 생성.
ComfyUI 기본 템플릿 video_ltx2_5_flf2v.json 의 하위 그래프를 API 그래프로 옮긴 것(프롬프트 보강 단계는 뺌).
  python3 tools/ltx_flf.py --start a.jpg --mid apex.jpg:2.5 --end b.jpg --prompt p.txt --w 1280 --h 704 --sec 5 --out x.mp4
라이브러리: from ltx_flf import render; render(start, end, text, w, h, sec, out, seed=None)
"""
import argparse, json, os, random, tempfile, time, urllib.request, uuid
from PIL import Image
from wan_flf import B, _upload, _post

NEG = ('blurry, out of focus, overexposed, underexposed, low contrast, washed out colors, excessive noise, grainy texture, '
       'flickering, motion blur, distorted proportions, deformed, extra limbs, extra eyes, misspelled text, distorted letters, '
       'subtitles, watermark, camera movement, zoom, low quality')
SIGMAS = '1.0, 0.99375, 0.9875, 0.98125, 0.975, 0.909375, 0.725, 0.421875, 0.0'


def _fit(p, w, h):
    """가운데 맞춰 w×h 로 잘라 줄인 그림을 임시 파일로."""
    im = Image.open(p).convert('RGB'); r = max(w / im.width, h / im.height)
    im = im.resize((round(im.width * r), round(im.height * r)), Image.LANCZOS)
    x, y = (im.width - w) // 2, (im.height - h) // 2
    out = os.path.join(tempfile.mkdtemp(), 'ltx_' + os.path.basename(p))
    im.crop((x, y, x + w, y + h)).save(out, quality=95)
    return out


def graph(guides, text, w, h, frames, seed, fps=24, strength=0.7, neg=NEG, ref_audio=None, ref_scale=3.0):
    """guides = [(업로드된 그림 이름, frame_idx, strength 또는 None)] — 0 = 첫 프레임, -1 = 끝, 중간은 8의 배수."""
    g = {
     '1': {'class_type': 'UNETLoader', 'inputs': {'unet_name': 'ltx-2.5-22b-distilled-transformer-comfy-int8-convrot.safetensors', 'weight_dtype': 'default'}},
     '2': {'class_type': 'VAELoader', 'inputs': {'vae_name': 'ltx-2.5-video-vae-bf16.safetensors'}},
     '3': {'class_type': 'VAELoader', 'inputs': {'vae_name': 'ltx-2.5-audio-vae-bf16.safetensors'}},
     '4': {'class_type': 'CLIPLoader', 'inputs': {'clip_name': 'gemma4-12b-with-proj-ltx-2.5-comfy-int8-convrot.safetensors', 'type': 'ltxv', 'device': 'default'}},
     '5': {'class_type': 'CLIPTextEncode', 'inputs': {'text': text, 'clip': ['4', 0]}},
     '6': {'class_type': 'CLIPTextEncode', 'inputs': {'text': neg, 'clip': ['4', 0]}},
     '7': {'class_type': 'LTXVConditioning', 'inputs': {'positive': ['5', 0], 'negative': ['6', 0], 'frame_rate': float(fps)}},
     '12': {'class_type': 'EmptyLTXVLatentVideo', 'inputs': {'width': w, 'height': h, 'length': frames, 'batch_size': 1}},
     '15': {'class_type': 'LTXVEmptyLatentAudio', 'inputs': {'frames_number': frames, 'frame_rate': fps, 'batch_size': 1, 'audio_vae': ['3', 0]}},
     '17': {'class_type': 'RandomNoise', 'inputs': {'noise_seed': seed}},
     '19': {'class_type': 'SamplerEulerAncestral', 'inputs': {'eta': 0.0, 's_noise': 1.0}},
     '20': {'class_type': 'ManualSigmas', 'inputs': {'sigmas': SIGMAS}},
     '22': {'class_type': 'LTXVSeparateAVLatent', 'inputs': {'av_latent': ['21', 1]}},
     '24': {'class_type': 'VAEDecodeTiled', 'inputs': {'samples': ['23', 2], 'vae': ['2', 0], 'tile_size': 512, 'overlap': 64,
            'temporal_size': 64, 'temporal_overlap': 16}},
     '25': {'class_type': 'LTXVAudioVAEDecode', 'inputs': {'samples': ['22', 1], 'audio_vae': ['3', 0]}},
     '26': {'class_type': 'CreateVideo', 'inputs': {'images': ['24', 0], 'audio': ['25', 0], 'fps': float(fps)}},
     '27': {'class_type': 'SaveVideo', 'inputs': {'video': ['26', 0], 'filename_prefix': 'ltx/flf', 'format': 'auto', 'codec': 'auto'}},
    }
    pos, neg_, lat = ['7', 0], ['7', 1], ['12', 0]
    model = ['1', 0]
    if ref_audio:   # 기준 음성(5초 안팎)으로 화자 목소리 고정 — anim/voices/README.md
        g['ra'] = {'class_type': 'LoadAudio', 'inputs': {'audio': ref_audio}}
        g['rb'] = {'class_type': 'LTXVReferenceAudio', 'inputs': {'model': ['1', 0], 'positive': pos, 'negative': neg_, 'reference_audio': ['ra', 0],
                   'audio_vae': ['3', 0], 'identity_guidance_scale': ref_scale, 'start_percent': 0.0, 'end_percent': 1.0}}
        model, pos, neg_ = ['rb', 0], ['rb', 1], ['rb', 2]
    for i, (img, idx, st) in enumerate(guides):
        a, b, c = 'g%dl' % i, 'g%dp' % i, 'g%da' % i
        g[a] = {'class_type': 'LoadImage', 'inputs': {'image': img}}
        g[b] = {'class_type': 'LTXVPreprocess', 'inputs': {'image': [a, 0], 'img_compression': 18}}
        g[c] = {'class_type': 'LTXVAddGuide', 'inputs': {'positive': pos, 'negative': neg_, 'vae': ['2', 0], 'latent': lat,
                'image': [b, 0], 'frame_idx': idx, 'strength': st if st is not None else strength}}
        pos, neg_, lat = [c, 0], [c, 1], [c, 2]
    g['16'] = {'class_type': 'LTXVConcatAVLatent', 'inputs': {'video_latent': lat, 'audio_latent': ['15', 0]}}
    g['18'] = {'class_type': 'LTXVDualCFGGuider', 'inputs': {'model': model, 'positive': pos, 'negative': neg_, 'video_cfg': 1.0, 'audio_cfg': 1.0}}
    g['21'] = {'class_type': 'SamplerCustomAdvanced', 'inputs': {'noise': ['17', 0], 'guider': ['18', 0], 'sampler': ['19', 0],
               'sigmas': ['20', 0], 'latent_image': ['16', 0]}}
    g['23'] = {'class_type': 'LTXVCropGuides', 'inputs': {'positive': pos, 'negative': neg_, 'latent': ['22', 0]}}
    return g


def render(start, end, text, w, h, sec, out, seed=None, fps=24, strength=0.7, mids=(), log=print, front=False, ref=None):
    """mids = [(그림, 초, strength 또는 None)] — 중간 고정 그림."""
    frames = sec * fps + 1
    assert (frames - 1) % 8 == 0, '프레임 수는 8k+1'
    seed = seed if seed is not None else random.randint(1, 2**31)
    guides = [(_upload(_fit(start, w, h)), 0, None)]
    for m, t, st in mids:
        guides.append((_upload(_fit(m, w, h)), int(round(t * fps / 8)) * 8, st))
    if end:
        guides.append((_upload(_fit(end, w, h)), -1, None))
    try:
        pid = _post('/prompt', {'prompt': graph(guides, text, w, h, frames, seed, fps, strength, ref_audio=_upload(ref) if ref else None), 'client_id': uuid.uuid4().hex, **({'front': True} if front else {})})['prompt_id']
    except urllib.error.HTTPError as e:
        raise RuntimeError(e.read().decode()[:3000])
    log('제출 %s seed %d %dx%d %df' % (pid, seed, w, h, frames)); t0 = time.time()
    while True:
        time.sleep(10)
        try:
            hist = json.load(urllib.request.urlopen(B + '/history/' + pid, timeout=30))
        except Exception as e:
            log('대기 중 연결 오류: %s' % e); time.sleep(20); continue
        if pid not in hist:
            continue
        st = hist[pid].get('status', {})
        if st.get('status_str') == 'error':
            raise RuntimeError(json.dumps(st.get('messages', [])[-1:], ensure_ascii=False)[:3000])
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
    ap.add_argument('--start', required=True); ap.add_argument('--end', default=None)
    ap.add_argument('--prompt', required=True); ap.add_argument('--out', required=True)
    ap.add_argument('--w', type=int, default=1280); ap.add_argument('--h', type=int, default=720)
    ap.add_argument('--sec', type=int, default=5); ap.add_argument('--seed', type=int, default=None)
    ap.add_argument('--strength', type=float, default=0.7)
    ap.add_argument('--ref', default=None, help='기준 음성 wav(화자 목소리 고정)')
    ap.add_argument('--front', action='store_true', help='대기열 맨 앞에 넣기')
    ap.add_argument('--mid', action='append', default=[], help='그림:초[:strength] (여러 번 가능)')
    a = ap.parse_args()
    mids = []
    for m in a.mid:
        parts = m.split(':'); mids.append((parts[0], float(parts[1]), float(parts[2]) if len(parts) > 2 else None))
    render(a.start, a.end, open(a.prompt, encoding='utf-8').read().strip(), a.w, a.h, a.sec, a.out, a.seed, strength=a.strength, mids=mids, front=a.front, ref=a.ref)
