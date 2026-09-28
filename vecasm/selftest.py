# -*- coding: utf-8 -*-
"""
selftest.py
-----------
Teste local (sem webcam, sem mediapipe) que fabrica 468 pontos falsos em 3
frames diferentes (simulando uma boca abrindo) e roda o pipeline completo de
geracao de ASM, so pra garantir que o codigo nao tem erro de sintaxe/logica
antes de voce testar com a webcam de verdade.
"""
import math
import numpy as np

from psx_face_core import CapturedFrame, build_topology, calibrate_mapper, build_full_program


def fake_landmarks(mouth_open: float):
    """468 pontos plausíveis num oval, com uma 'boca' que abre proporcionalmente a mouth_open (0..1)."""
    pts = []
    rng = np.random.default_rng(42)
    for i in range(468):
        angle = 2 * math.pi * i / 468
        r = 100 + 5 * math.sin(angle * 3)
        x = 160 + r * math.cos(angle) * 0.8
        y = 120 + r * math.sin(angle)
        pts.append((x, y))
    # simula alguns pontos de "boca" (indices arbitrarios) se afastando verticalmente
    mouth_indices = [61, 291, 13, 14, 78, 308, 17, 0]
    for mi in mouth_indices:
        x, y = pts[mi]
        pts[mi] = (x, y + 10 * mouth_open * (1 if mi % 2 == 0 else -1))
    return pts


def run():
    frames_landmarks = [fake_landmarks(0.0), fake_landmarks(0.5), fake_landmarks(1.0)]
    frames = [CapturedFrame(landmarks_px=lm, image_bgr=None, label=f"teste_{i}")
              for i, lm in enumerate(frames_landmarks)]

    # monkeypatch: nao dependemos do mediapipe para o selftest -> substitui
    # select_landmark_indices por uma versao que nao chama mediapipe.
    import psx_face_core as core
    core.select_landmark_indices = lambda density, max_points=None, hollow=True: list(range(0, 468, 7))  # ~67 pontos, leve

    for mode in ("polygon", "wireframe"):
        text, stats = build_full_program(frames, density="low", mode=mode, hold_vblanks=6,
                                          exe_path=r"\RelPSX\Teste.exe")
        assert "ProgramStart:" in text
        assert "FrameTable:" in text
        assert text.count("Frame0000:") == 1
        assert text.count("Frame0002:") == 1
        assert ".close" in text
        print(f"[OK] modo={mode} stats={stats}")
        out_path = f"/tmp/selftest_{mode}.asm"
        with open(out_path, "w") as f:
            f.write(text)
        print(f"     -> escrito em {out_path} ({len(text)} bytes)")

    print("\nTodos os testes passaram.")


if __name__ == "__main__":
    run()