# -*- coding: utf-8 -*-
"""
gerar_face_asm.py
-------------------
Ponto de entrada. Gera um arquivo .asm (PS1 / armips) animando polígonos
extraídos de expressões faciais capturadas AO VIVO pela webcam.

Exemplos de uso:

    # captura manual: 6 expressões (aperte ESPACO pra cada uma), malha leve, colorido
    python gerar_face_asm.py --frames 6 --density low --mode polygon -o FaceAnim.asm

    # captura automatica de 12 frames a cada 0.3s (ex.: um piscar de olhos)
    # (dentro da janela, aperte a tecla A para iniciar o modo automatico)
    python gerar_face_asm.py --frames 12 --interval 0.3 -o Piscada.asm

    # malha mais detalhada, animacao mais lenta (mais VBlanks por frame)
    python gerar_face_asm.py --frames 8 --density medium --hold 10 -o Expressoes.asm

    # MODO INFINITO: sem numero fixo de quadros, grava enquanto voce quiser
    # (aperte ESPACO/A para capturar e Q quando quiser parar e gerar o .asm)
    python gerar_face_asm.py --infinite --density low -o SessaoLonga.asm
"""
from __future__ import annotations
import argparse
import os
import sys
from typing import List

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from psx_face_core import CapturedFrame, build_full_program  # noqa: E402


def _generate(frames: List[CapturedFrame], args):
    def progress(i, n):
        print(f"  gerando frame {i}/{n}...")

    text, stats = build_full_program(
        frames,
        density=args.density,
        mode=args.mode,
        hold_vblanks=args.hold,
        exe_path=args.exe_path,
        max_primitives_per_frame=args.max_primitives,
        progress_cb=progress,
    )
    with open(args.output, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)

    print("\n=== OK ===")
    for k, v in stats.items():
        print(f"  {k}: {v}")
    print(f"Arquivo gerado: {os.path.abspath(args.output)}")
    print("Monte/compile com armips (mesma ferramenta usada no testeLinhas.asm) para obter o .exe do PS1.")


def build_parser():
    p = argparse.ArgumentParser(
        description="Captura expressoes faciais AO VIVO pela webcam e gera uma animacao "
                    "de poligonos em ASM (armips) para o PS1."
    )
    p.add_argument("-o", "--output", default="FaceAnim.asm", help="arquivo .asm de saida")
    p.add_argument("--density", choices=["low", "medium", "high"], default="low",
                   help="quantidade de pontos da malha facial (low=~130, medium=~230, high=468)")
    p.add_argument("--mode", choices=["polygon", "wireframe"], default="polygon",
                   help="polygon = triangulos GPU coloridos (GP0 20h); wireframe = so as arestas (GP0 40h)")
    p.add_argument("--hold", type=int, default=6,
                   help="quantos VBlanks cada frame fica visivel (60Hz/hold = fps aproximado)")
    p.add_argument("--exe-path", default=r"\RelPSX\FaceAnim.exe", help="caminho interno do .create do armips")
    p.add_argument("--max-primitives", type=int, default=None,
                   help="limite de seguranca de triangulos/linhas por frame")

    p.add_argument("--frames", type=int, default=8,
                   help="quantos frames capturar antes de gerar o .asm (ignorado se --infinite for usado)")
    p.add_argument("--infinite", action="store_true",
                   help="MODO INFINITO: nao limita o numero de quadros; a captura continua ate "
                        "voce apertar Q. Util para sessoes longas e livres de expressoes.")
    p.add_argument("--camera", type=int, default=0, help="indice da camera (cv2.VideoCapture)")
    p.add_argument("--no-mirror", action="store_true", help="nao espelhar a imagem da webcam")
    p.add_argument("--interval", type=float, default=0.35,
                   help="intervalo (s) entre capturas quando o modo automatico (tecla A) estiver ativo")
    return p


def main(argv=None):
    parser = build_parser()
    args = parser.parse_args(argv)

    from capture_webcam import capture_frames
    frames = capture_frames(
        camera_index=args.camera,
        target_frames=None if args.infinite else args.frames,
        mirror=not args.no_mirror,
        auto_interval=args.interval,
    )
    print(f"\nCaptura finalizada com {len(frames)} quadros. Gerando .asm...")
    _generate(frames, args)


if __name__ == "__main__":
    main()