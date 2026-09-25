"""
psx_face_capture.py
Captura expressões faciais e converte em polígonos PSX
Baseado nas especificações PSXSPX (GPU Render Polygon Commands)
"""

import cv2
import mediapipe as mp
import numpy as np
from dataclasses import dataclass
from typing import List, Tuple

# ============================================================
# Configurações baseadas nas especificações PSX
# ============================================================
PSX_SCREEN_WIDTH = 320
PSX_SCREEN_HEIGHT = 240
PSX_DRAW_AREA_X1 = 0
PSX_DRAW_AREA_Y1 = 0
PSX_DRAW_AREA_X2 = 319
PSX_DRAW_AREA_Y2 = 239

# Cores PSX (formato CCBbGgRrh - 24bit RGB no comando GP0)
PSX_COLOR_SKIN     = 0x00FFCC99  # Tom de pele
PSX_COLOR_DARK     = 0x00202020  # Sombra/contorno
PSX_COLOR_WHITE    = 0x00FFFFFF  # Branco (olhos)
PSX_COLOR_RED      = 0x00FF0000  # Vermelho (boca)
PSX_COLOR_BLACK    = 0x00000000  # Preto

@dataclass
class PSXVertex:
    """Representa um vértice no formato PSX (YyyyXxxh)"""
    x: int  # 11 bits signed (-1024..+1023)
    y: int  # 11 bits signed (-1024..+1023)
    
    def to_psx_word(self) -> int:
        """Converte para formato de 32 bits: YyyyXxxh"""
        x_masked = self.x & 0x7FF
        y_masked = self.y & 0x7FF
        return (y_masked << 16) | x_masked

@dataclass
class PSXPolygon:
    """Representa um polígono PSX"""
    color: int
    vertices: List[PSXVertex]
    is_quad: bool = False
    
    def to_psx_commands(self, command: int) -> List[int]:
        """
        Gera lista de words para enviar à GPU via GP0
        
        command: 0x20 (tri opaque), 0x28 (quad opaque),
                 0x30 (tri shaded), 0x38 (quad shaded)
        """
        words = []
        
        # Primeiro word: cor + comando
        # CCBbGgRrh - o comando vai nos bits 24-31
        color_word = (command << 24) | (self.color & 0x00FFFFFF)
        words.append(color_word)
        
        # Vértices
        for v in self.vertices:
            words.append(v.to_psx_word())
        
        return words

# ============================================================
# Detector de Face usando MediaPipe
# ============================================================
class FaceLandmarkDetector:
    """Detecta landmarks faciais e os converte para coordenadas PSX"""
    
    # Índices dos landmarks MediaPipe FaceMesh
    FACE_OVAL = [10, 338, 297, 332, 284, 251, 389, 356, 454, 323, 361, 288,
                 397, 365, 379, 378, 400, 377, 152, 148, 176, 149, 150, 136,
                 172, 58, 132, 93, 234, 127, 162, 21, 54, 103, 67, 109]
    
    LEFT_EYE = [33, 7, 163, 144, 145, 153, 154, 155, 133, 173, 157, 158, 159, 160, 161, 246]
    RIGHT_EYE = [362, 382, 381, 380, 374, 373, 390, 249, 263, 466, 388, 387, 386, 385, 384, 398]
    
    LIPS_OUTER = [61, 146, 91, 181, 84, 17, 314, 405, 321, 375, 291, 409, 270, 269, 267, 0, 37, 39, 40, 185]
    
    LEFT_EYEBROW = [70, 63, 105, 66, 107, 55, 65, 52, 53, 46]
    RIGHT_EYEBROW = [300, 293, 334, 296, 336, 285, 295, 282, 283, 276]
    
    NOSE = [1, 2, 98, 327, 168, 6, 197, 195, 5, 4, 19, 94, 2]
    
    def __init__(self):
        self.mp_face_mesh = mp.solutions.face_mesh
        self.face_mesh = self.mp_face_mesh.FaceMesh(
            max_num_faces=1,
            refine_landmarks=True,
            min_detection_confidence=0.5,
            min_tracking_confidence=0.5
        )
    
    def detect(self, frame: np.ndarray) -> dict:
        """
        Detecta landmarks e retorna dicionário com coordenadas normalizadas
        para o espaço PSX (320x240)
        """
        h, w = frame.shape[:2]
        rgb = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
        results = self.face_mesh.process(rgb)
        
        if not results.multi_face_landmarks:
            return None
        
        face_landmarks = results.multi_face_landmarks[0]
        
        # Converte landmarks para coordenadas PSX
        landmarks_psx = {}
        for idx, lm in enumerate(face_landmarks.landmark):
            # MediaPipe: x,y em [0,1] normalizado
            # PSX: 320x240 com origem no topo-esquerda
            x = int(lm.x * PSX_SCREEN_WIDTH)
            y = int(lm.y * PSX_SCREEN_HEIGHT)
            # Clamp para área de desenho
            x = max(0, min(PSX_SCREEN_WIDTH - 1, x))
            y = max(0, min(PSX_SCREEN_HEIGHT - 1, y))
            landmarks_psx[idx] = (x, y)
        
        return landmarks_psx

# ============================================================
# Construtor de Polígonos PSX a partir de Landmarks
# ============================================================
class PSXFaceMeshBuilder:
    """
    Constrói malha de polígonos PSX a partir de landmarks faciais
    Usa comandos GP0(20h) e GP0(28h) para triângulos/quadriláteros
    """
    
    def __init__(self):
        self.polygons: List[PSXPolygon] = []
    
    def _v(self, landmarks: dict, idx: int) -> PSXVertex:
        """Helper: retorna PSXVertex de um landmark"""
        x, y = landmarks[idx]
        return PSXVertex(x, y)
    
    def build_face_oval(self, landmarks: dict) -> List[PSXPolygon]:
        """Constrói o contorno do rosto como poly-line/triângulos"""
        polygons = []
        indices = FaceLandmarkDetector.FACE_OVAL
        
        # Cria triângulos em leque a partir do centro do rosto
        # Centro aproximado: landmark 1 (nariz)
        center = self._v(landmarks, 1)
        
        for i in range(len(indices) - 1):
            v1 = self._v(landmarks, indices[i])
            v2 = self._v(landmarks, indices[i + 1])
            
            poly = PSXPolygon(
                color=PSX_COLOR_SKIN,
                vertices=[center, v1, v2],
                is_quad=False
            )
            polygons.append(poly)
        
        # Fecha o oval
        v_last = self._v(landmarks, indices[-1])
        v_first = self._v(landmarks, indices[0])
        poly = PSXPolygon(
            color=PSX_COLOR_SKIN,
            vertices=[center, v_last, v_first],
            is_quad=False
        )
        polygons.append(poly)
        
        return polygons
    
    def build_eye(self, landmarks: dict, eye_indices: List[int],
                  color: int = PSX_COLOR_WHITE) -> List[PSXPolygon]:
        """Constrói um olho como polígono"""
        polygons = []
        
        # Ponto central do olho (média dos cantos)
        left_corner = self._v(landmarks, eye_indices[0])
        right_corner = self._v(landmarks, eye_indices[8])
        center_x = (left_corner.x + right_corner.x) // 2
        center_y = (left_corner.y + right_corner.y) // 2
        center = PSXVertex(center_x, center_y)
        
        # Cria triângulos em leque
        for i in range(0, len(eye_indices) - 1, 2):
            v1 = self._v(landmarks, eye_indices[i])
            v2 = self._v(landmarks, eye_indices[i + 1])
            poly = PSXPolygon(
                color=color,
                vertices=[center, v1, v2]
            )
            polygons.append(poly)
        
        return polygons
    
    def build_lips(self, landmarks: dict) -> List[PSXPolygon]:
        """Constrói os lábios como quadriláteros"""
        polygons = []
        indices = FaceLandmarkDetector.LIPS_OUTER
        
        # Ponto central da boca
        center = self._v(landmarks, 13)  # lábio superior centro
        
        # Cria quadriláteros ao redor da boca
        n = len(indices)
        for i in range(0, n - 2, 2):
            v1 = self._v(landmarks, indices[i])
            v2 = self._v(landmarks, indices[i + 1])
            v3 = self._v(landmarks, indices[i + 2])
            
            poly = PSXPolygon(
                color=PSX_COLOR_RED,
                vertices=[center, v1, v2, v3],
                is_quad=True
            )
            polygons.append(poly)
        
        return polygons
    
    def build_all(self, landmarks: dict) -> List[PSXPolygon]:
        """Constrói a malha completa do rosto"""
        self.polygons = []
        
        # 1. Contorno do rosto (fundo)
        self.polygons.extend(self.build_face_oval(landmarks))
        
        # 2. Olhos
        self.polygons.extend(self.build_eye(
            landmarks, FaceLandmarkDetector.LEFT_EYE, PSX_COLOR_WHITE))
        self.polygons.extend(self.build_eye(
            landmarks, FaceLandmarkDetector.RIGHT_EYE, PSX_COLOR_WHITE))
        
        # 3. Sobrancelhas
        self.polygons.extend(self.build_eye(
            landmarks, FaceLandmarkDetector.LEFT_EYEBROW, PSX_COLOR_DARK))
        self.polygons.extend(self.build_eye(
            landmarks, FaceLandmarkDetector.RIGHT_EYEBROW, PSX_COLOR_DARK))
        
        # 4. Nariz (triângulos)
        nose_indices = [1, 2, 98, 327, 168, 6, 197, 195]
        nose_center = self._v(landmarks, 4)
        for i in range(len(nose_indices) - 1):
            v1 = self._v(landmarks, nose_indices[i])
            v2 = self._v(landmarks, nose_indices[i + 1])
            poly = PSXPolygon(
                color=PSX_COLOR_DARK,
                vertices=[nose_center, v1, v2]
            )
            self.polygons.append(poly)
        
        # 5. Lábios
        self.polygons.extend(self.build_lips(landmarks))
        
        return self.polygons

# ============================================================
# Gerador de Código ASM para PSX
# ============================================================
class PSXAsmGenerator:
    """
    Gera código assembly MIPS para renderizar polígonos na GPU PSX
    
    Baseado na especificação:
    - GP0(20h..3Fh) para polígonos
    - Porta GP0 em 1F801810h
    - Porta GP1 em 1F801814h
    """
    
    def __init__(self):
        self.output_lines = []
        self.label_counter = 0
    
    def _label(self, prefix: str) -> str:
        self.label_counter += 1
        return f"{prefix}_{self.label_counter}"
    
    def generate_header(self) -> str:
        """Gera cabeçalho do arquivo ASM"""
        return """
; ============================================================
; PSX Face Renderer - Gerado automaticamente
; Baseado nas especificações PSXSPX
; ============================================================

.psx
.create "\\RelPSX\\FaceRenderer.exe", 0x80010000-0x800

.org 0x80010000-0x800

.db "PS-X EXE"
.dw 0
.dw 0
.dw 0x80010000
.dw 0xFFFFFFFF
.dw 0x80010000
.dw ProgramEnd-ProgramStart
.dw 0
.dw 0
.dw 0
.dw 0
.dw 0x801FFF00

.org 0x80010000

ProgramStart:
    ; ============================================================
    ; Inicialização da GPU
    ; ============================================================
    lui     t3, 0x1F80              ; IO_BASE = 1F800000h
    
    ; Reset GPU - GP1(00h)
    li      t0, 0x00000000
    sw      t0, 0x1814(t3)
    
    ; Display Enable - GP1(03h)
    li      t0, 0x03000000
    sw      t0, 0x1814(t3)
    
    ; Display Mode 320x240 16bpp NTSC - GP1(08h)
    li      t0, 0x08000001
    sw      t0, 0x1814(t3)
    
    ; H Display Range - GP1(06h)
    li      t0, 0x06C60260
    sw      t0, 0x1814(t3)
    
    ; V Display Range - GP1(07h)
    li      t0, 0x07042018
    sw      t0, 0x1814(t3)
    
    ; Drawing Area Top-Left - GP0(E3h)
    li      t0, 0xE3000000
    sw      t0, 0x1810(t3)
    
    ; Drawing Area Bottom-Right - GP0(E4h)
    li      t0, 0xE403BD3F
    sw      t0, 0x1810(t3)
    
    ; Drawing Offset - GP0(E5h)
    li      t0, 0xE5000000
    sw      t0, 0x1810(t3)
    
    li      sp, 0x801FFF00
    
    ; ============================================================
    ; Limpar tela (fundo preto)
    ; GP0(02h) - Fill Rectangle in VRAM
    ; ============================================================
    li      t0, 0x02000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00000000              ; Top-left (0,0)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00140              ; Height=240, Width=320
    sw      t0, 0x1810(t3)
"""
    
    def generate_polygon_renderer(self, polygons: List[PSXPolygon]) -> str:
        """
        Gera código ASM que renderiza cada polígono
        
        Estrutura por polígono:
        1. Enviar comando color+command para GP0
        2. Enviar cada vértice para GP0
        """
        lines = []
        lines.append("\n; ============================================================")
        lines.append("; Renderização da Malha Facial")
        lines.append(f"; Total de polígonos: {len(polygons)}")
        lines.append("; ============================================================\n")
        
        for i, poly in enumerate(polygons):
            # Determina comando baseado no tipo
            if poly.is_quad:
                command = 0x28  # GP0(28h) - Monochrome four-point polygon
            else:
                command = 0x20  # GP0(20h) - Monochrome three-point polygon
            
            color_word = (command << 24) | (poly.color & 0x00FFFFFF)
            
            lines.append(f"    ; --- Polígono {i} ---")
            lines.append(f"    li      t0, 0x{color_word:08X}")
            lines.append(f"    sw      t0, 0x1810(t3)")
            
            for j, v in enumerate(poly.vertices):
                v_word = v.to_psx_word()
                lines.append(f"    li      t0, 0x{v_word:08X}   ; V{j} ({v.x},{v.y})")
                lines.append(f"    sw      t0, 0x1810(t3)")
            
            lines.append("")
        
        return "\n".join(lines)
    
    def generate_display_loop(self) -> str:
        """Gera loop infinito para manter a imagem na tela"""
        return """
    ; ============================================================
    ; Loop de exibição
    ; ============================================================
DisplayLoop:
    j       DisplayLoop
    nop

ProgramEnd:
"""
    
    def generate_full_asm(self, polygons: List[PSXPolygon]) -> str:
        """Gera arquivo ASM completo"""
        parts = [
            self.generate_header(),
            self.generate_polygon_renderer(polygons),
            self.generate_display_loop()
        ]
        return "\n".join(parts)

# ============================================================
# Pipeline Principal
# ============================================================
class PSXFacePipeline:
    """Pipeline completo: webcam → landmarks → polígonos → ASM"""
    
    def __init__(self):
        self.detector = FaceLandmarkDetector()
        self.builder = PSXFaceMeshBuilder()
        self.generator = PSXAsmGenerator()
    
    def process_frame(self, frame: np.ndarray) -> List[PSXPolygon]:
        """Processa um frame e retorna lista de polígonos PSX"""
        landmarks = self.detector.detect(frame)
        if landmarks is None:
            return []
        return self.builder.build_all(landmarks)
    
    def export_asm(self, polygons: List[PSXPolygon],
                   filename: str = "face_renderer.asm"):
        """Exporta polígonos como código ASM PSX"""
        asm_code = self.generator.generate_full_asm(polygons)
        with open(filename, 'w') as f:
            f.write(asm_code)
        print(f"[OK] Código ASM salvo em: {filename}")
        print(f"     Total de polígonos: {len(polygons)}")
        print(f"     Tamanho estimado: {len(asm_code)} bytes")

# ============================================================
# Execução
# ============================================================
if __name__ == "__main__":
    pipeline = PSXFacePipeline()
    
    # Abre webcam
    cap = cv2.VideoCapture(0)
    if not cap.isOpened():
        print("[ERRO] Não foi possível abrir a webcam")
        exit(1)
    
    print("[INFO] Pressione 'S' para salvar o frame atual como ASM")
    print("[INFO] Pressione 'Q' para sair")
    
    while True:
        ret, frame = cap.read()
        if not ret:
            break
        
        # Espelha horizontalmente (efeito espelho)
        frame = cv2.flip(frame, 1)
        
        # Detecta landmarks e desenha
        landmarks = pipeline.detector.detect(frame)
        
        if landmarks:
            # Desenha os landmarks no frame para visualização
            for idx, (x, y) in landmarks.items():
                # Converte de volta para coordenadas do frame
                fx = int(x * frame.shape[1] / PSX_SCREEN_WIDTH)
                fy = int(y * frame.shape[0] / PSX_SCREEN_HEIGHT)
                cv2.circle(frame, (fx, fy), 1, (0, 255, 0), -1)
            
            cv2.putText(frame, "Face detectada - pressione 'S' para exportar",
                       (10, 30), cv2.FONT_HERSHEY_SIMPLEX, 0.6, (0, 255, 0), 2)
        else:
            cv2.putText(frame, "Nenhuma face detectada",
                       (10, 30), cv2.FONT_HERSHEY_SIMPLEX, 0.6, (0, 0, 255), 2)
        
        cv2.imshow("PSX Face Capture", frame)
        
        key = cv2.waitKey(1) & 0xFF
        
        if key == ord('s') and landmarks:
            # Constrói polígonos e exporta
            polygons = pipeline.builder.build_all(landmarks)
            pipeline.export_asm(polygons, "face_renderer.asm")
        
        elif key == ord('q'):
            break
    
    cap.release()
    cv2.destroyAllWindows()