const canvas = document.getElementById('editor-canvas');
const ctx = canvas.getContext('2d');
const container = document.getElementById('canvas-container');

// State
let polygons = [];
let currentPoly = null;
let selectedPolyIndex = -1;
let selectedVertexIndex = -1;

let currentTool = 'select'; // select, draw
let snapSize = 8;
let resW = 320;
let resH = 240;
let centerOrigin = false;

// Viewport
let scale = 1;
let offsetX = 0;
let offsetY = 0;
let isPanning = false;
let panStartX = 0;
let panStartY = 0;

// Draw State
let isDrawing = false;
let tempVertices = [];
let mousePos = { x: 0, y: 0 };
let draggedVertex = null;

// UI Elements
const btnSelect = document.getElementById('btn-select');
const btnDraw = document.getElementById('btn-draw');
const btnDelete = document.getElementById('btn-delete');
const btnClear = document.getElementById('btn-clear');
const layerList = document.getElementById('layer-list');
const asmOutput = document.getElementById('asm-output');
const selShading = document.getElementById('sel-shading');
const propsContent = document.getElementById('props-content');
const emptyMsg = document.querySelector('.empty-msg');
const colorsContainer = document.getElementById('colors-container');
const originMarker = document.getElementById('origin-marker');

let bgImage = null;

// Initialization
function init() {
    canvas.width = resW;
    canvas.height = resH;
    
    // Center canvas in container initially
    offsetX = (container.clientWidth - resW) / 2;
    offsetY = (container.clientHeight - resH) / 2;
    
    updateWorkspace();
    setupEvents();
    render();
}

function updateWorkspace() {
    canvas.style.transform = `translate(${offsetX}px, ${offsetY}px) scale(${scale})`;
    canvas.style.transformOrigin = '0 0';
    
    if (centerOrigin) {
        originMarker.style.display = 'block';
        originMarker.style.left = (offsetX + (resW/2)*scale) + 'px';
        originMarker.style.top = (offsetY + (resH/2)*scale) + 'px';
    } else {
        originMarker.style.display = 'none';
    }
}

// Coordinate mapping
function getMouseCoords(e) {
    const rect = container.getBoundingClientRect();
    let cx = e.clientX - rect.left;
    let cy = e.clientY - rect.top;
    
    let x = (cx - offsetX) / scale;
    let y = (cy - offsetY) / scale;
    
    return { x, y };
}

function snap(val) {
    if (snapSize <= 1) return Math.round(val);
    return Math.round(val / snapSize) * snapSize;
}

// Events
function setupEvents() {
    // Tools
    btnSelect.addEventListener('click', () => setTool('select'));
    btnDraw.addEventListener('click', () => setTool('draw'));
    btnDelete.addEventListener('click', deleteSelected);
    btnClear.addEventListener('click', () => {
        polygons = [];
        selectPoly(-1);
        updateLayers();
    });
    
    document.getElementById('grid-snap').addEventListener('change', (e) => {
        snapSize = parseInt(e.target.value);
    });
    
    document.getElementById('screen-res').addEventListener('change', (e) => {
        let parts = e.target.value.split('x');
        resW = parseInt(parts[0]);
        resH = parseInt(parts[1]);
        canvas.width = resW;
        canvas.height = resH;
        updateWorkspace();
        render();
    });
    
    document.getElementById('chk-center-origin').addEventListener('change', (e) => {
        centerOrigin = e.target.checked;
        updateWorkspace();
        updateAsm();
    });
    
    // Background Image
    document.getElementById('btn-bg-image').addEventListener('click', () => {
        document.getElementById('bg-input').click();
    });
    
    document.getElementById('bg-input').addEventListener('change', (e) => {
        if (e.target.files && e.target.files[0]) {
            let reader = new FileReader();
            reader.onload = function(event) {
                let img = new Image();
                img.onload = function() {
                    bgImage = img;
                    render();
                }
                img.src = event.target.result;
            }
            reader.readAsDataURL(e.target.files[0]);
        }
    });
    
    // Canvas Mouse
    container.addEventListener('mousedown', onMouseDown);
    container.addEventListener('mousemove', onMouseMove);
    container.addEventListener('mouseup', onMouseUp);
    container.addEventListener('wheel', onWheel, {passive: false});
    
    // Keyboard
    window.addEventListener('keydown', (e) => {
        if (e.key === 'Delete') deleteSelected();
        if (e.key === 's' || e.key === 'S') setTool('select');
        if (e.key === 'd' || e.key === 'D') setTool('draw');
        if (e.key === 'Enter' && currentTool === 'draw') finishDrawing();
        if (e.key === 'Escape' && currentTool === 'draw') {
            isDrawing = false;
            tempVertices = [];
            render();
        }
    });
    
    // Copy Asm
    document.getElementById('btn-copy-asm').addEventListener('click', () => {
        asmOutput.select();
        document.execCommand('copy');
        alert("Código Assembly copiado para a área de transferência!");
    });
    
    // Properties
    selShading.addEventListener('change', (e) => {
        if (selectedPolyIndex > -1) {
            polygons[selectedPolyIndex].shading = e.target.value;
            buildPropertiesPanel();
            render();
        }
    });
}

function setTool(tool) {
    currentTool = tool;
    btnSelect.classList.toggle('active', tool === 'select');
    btnDraw.classList.toggle('active', tool === 'draw');
    
    if (tool !== 'draw') {
        isDrawing = false;
        tempVertices = [];
        render();
    }
}

let isDraggingPoly = false;
let polyDragStartX = 0;
let polyDragStartY = 0;

// Mouse Logic
function onMouseDown(e) {
    if (e.button === 1 || (e.button === 0 && e.altKey)) {
        isPanning = true;
        panStartX = e.clientX - offsetX;
        panStartY = e.clientY - offsetY;
        return;
    }
    
    let coords = getMouseCoords(e);
    let sx = snap(coords.x);
    let sy = snap(coords.y);
    
    if (currentTool === 'draw') {
        if (!isDrawing) {
            isDrawing = true;
            tempVertices = [{x: sx, y: sy}];
        } else {
            // Se clicou perto do primeiro vértice, fecha o polígono
            let first = tempVertices[0];
            let dist = Math.hypot(first.x - sx, first.y - sy);
            if (dist < 10 / scale && tempVertices.length >= 3) {
                finishDrawing();
            } else {
                tempVertices.push({x: sx, y: sy});
            }
        }
        render();
        return;
    }
    
    if (currentTool === 'select') {
        // Verifica se clicou em um vértice do polígono selecionado
        if (selectedPolyIndex > -1) {
            let poly = polygons[selectedPolyIndex];
            for (let i = 0; i < poly.vertices.length; i++) {
                let v = poly.vertices[i];
                let dist = Math.hypot(v.x - coords.x, v.y - coords.y);
                if (dist < 8 / scale) {
                    draggedVertex = v;
                    selectedVertexIndex = i;
                    buildPropertiesPanel();
                    render();
                    return;
                }
            }
        }
        
        // Verifica se clicou dentro de algum polígono
        selectedVertexIndex = -1;
        let found = -1;
        for (let i = polygons.length - 1; i >= 0; i--) {
            if (isPointInPoly(coords, polygons[i].vertices)) {
                found = i;
                break;
            }
        }
        
        selectPoly(found);
        
        if (found > -1) {
            isDraggingPoly = true;
            polyDragStartX = coords.x;
            polyDragStartY = coords.y;
        }
    }
}

function onMouseMove(e) {
    if (isPanning) {
        offsetX = e.clientX - panStartX;
        offsetY = e.clientY - panStartY;
        updateWorkspace();
        return;
    }
    
    let coords = getMouseCoords(e);
    mousePos = coords;
    
    if (draggedVertex) {
        draggedVertex.x = snap(coords.x);
        draggedVertex.y = snap(coords.y);
        render();
        return;
    }
    
    if (isDraggingPoly && selectedPolyIndex > -1) {
        let dx = coords.x - polyDragStartX;
        let dy = coords.y - polyDragStartY;
        
        // Aplica o snap ao deslocamento para manter o polígono alinhado à grade
        let snappedDx = snap(polyDragStartX + dx) - snap(polyDragStartX);
        let snappedDy = snap(polyDragStartY + dy) - snap(polyDragStartY);
        
        if (snappedDx !== 0 || snappedDy !== 0) {
            let poly = polygons[selectedPolyIndex];
            for (let i = 0; i < poly.vertices.length; i++) {
                poly.vertices[i].x += snappedDx;
                poly.vertices[i].y += snappedDy;
            }
            polyDragStartX += snappedDx;
            polyDragStartY += snappedDy;
            render();
        }
        return;
    }
    
    if (isDrawing) {
        render();
    }
}

function onMouseUp(e) {
    isPanning = false;
    isDraggingPoly = false;
    if (draggedVertex) {
        draggedVertex = null;
        updateAsm();
    }
    if (selectedPolyIndex > -1) {
        updateAsm();
    }
}

function onWheel(e) {
    e.preventDefault();
    let zoomFactor = 1.1;
    let oldScale = scale;
    
    if (e.deltaY < 0) scale *= zoomFactor;
    else scale /= zoomFactor;
    
    scale = Math.max(0.5, Math.min(scale, 10));
    
    // Zoom around mouse
    let rect = container.getBoundingClientRect();
    let mx = e.clientX - rect.left;
    let my = e.clientY - rect.top;
    
    offsetX = mx - (mx - offsetX) * (scale / oldScale);
    offsetY = my - (my - offsetY) * (scale / oldScale);
    
    updateWorkspace();
}

function finishDrawing() {
    if (tempVertices.length >= 3) {
        polygons.push({
            name: 'Poligono_' + polygons.length,
            vertices: [...tempVertices],
            shading: 'flat',
            colors: ['#00FF00']
        });
        selectPoly(polygons.length - 1);
        updateLayers();
    }
    isDrawing = false;
    tempVertices = [];
    setTool('select');
    render();
}

function selectPoly(index) {
    selectedPolyIndex = index;
    buildPropertiesPanel();
    updateLayers();
    render();
}

function deleteSelected() {
    if (selectedVertexIndex > -1 && selectedPolyIndex > -1) {
        let poly = polygons[selectedPolyIndex];
        if (poly.vertices.length > 3) {
            poly.vertices.splice(selectedVertexIndex, 1);
            if (poly.shading === 'gouraud') poly.colors.splice(selectedVertexIndex, 1);
            selectedVertexIndex = -1;
            buildPropertiesPanel();
            updateAsm();
            render();
        } else {
            alert("Polígono precisa de no mínimo 3 vértices!");
        }
        return;
    }
    
    if (selectedPolyIndex > -1) {
        polygons.splice(selectedPolyIndex, 1);
        selectPoly(-1);
    }
}

// Render
function render() {
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    
    if (bgImage) {
        ctx.globalAlpha = 0.5;
        ctx.drawImage(bgImage, 0, 0, resW, resH);
        ctx.globalAlpha = 1.0;
    }
    
    // Draw polygons
    for (let i = 0; i < polygons.length; i++) {
        drawPolygon(polygons[i], i === selectedPolyIndex);
    }
    
    // Draw temp polygon
    if (isDrawing && tempVertices.length > 0) {
        ctx.strokeStyle = '#fff';
        ctx.lineWidth = 1;
        ctx.setLineDash([5, 5]);
        ctx.beginPath();
        ctx.moveTo(tempVertices[0].x, tempVertices[0].y);
        for (let i = 1; i < tempVertices.length; i++) {
            ctx.lineTo(tempVertices[i].x, tempVertices[i].y);
        }
        ctx.lineTo(snap(mousePos.x), snap(mousePos.y));
        ctx.stroke();
        ctx.setLineDash([]);
        
        ctx.fillStyle = '#ff0';
        tempVertices.forEach(v => {
            ctx.fillRect(v.x - 3, v.y - 3, 6, 6);
        });
    }
    
    updateAsm();
}

function drawPolygon(poly, isSelected) {
    if (poly.vertices.length < 3) return;
    
    // Simular Gouraud ou Flat
    ctx.beginPath();
    ctx.moveTo(poly.vertices[0].x, poly.vertices[0].y);
    for (let i = 1; i < poly.vertices.length; i++) {
        ctx.lineTo(poly.vertices[i].x, poly.vertices[i].y);
    }
    ctx.closePath();
    
    ctx.fillStyle = poly.colors[0]; // Simplificação visual web (HTML Canvas n faz gouraud fácil)
    ctx.fill();
    
    ctx.strokeStyle = isSelected ? '#00FFFF' : '#555';
    ctx.lineWidth = isSelected ? 2 : 1;
    ctx.stroke();
    
    if (isSelected) {
        poly.vertices.forEach((v, idx) => {
            ctx.fillStyle = (idx === selectedVertexIndex) ? '#FF0000' : '#FFFFFF';
            ctx.fillRect(v.x - 4, v.y - 4, 8, 8);
        });
    }
}

// Hit Test
function isPointInPoly(pt, vertices) {
    let isInside = false;
    for (let i = 0, j = vertices.length - 1; i < vertices.length; j = i++) {
        let xi = vertices[i].x, yi = vertices[i].y;
        let xj = vertices[j].x, yj = vertices[j].y;
        let intersect = ((yi > pt.y) != (yj > pt.y)) && (pt.x < (xj - xi) * (pt.y - yi) / (yj - yi) + xi);
        if (intersect) isInside = !isInside;
    }
    return isInside;
}

// UI Updates
function updateLayers() {
    layerList.innerHTML = '';
    polygons.forEach((poly, idx) => {
        let li = document.createElement('li');
        li.textContent = poly.name;
        if (idx === selectedPolyIndex) li.classList.add('selected');
        li.onclick = () => selectPoly(idx);
        layerList.appendChild(li);
    });
}

function buildPropertiesPanel() {
    if (selectedPolyIndex === -1) {
        emptyMsg.style.display = 'block';
        propsContent.style.display = 'none';
        return;
    }
    
    emptyMsg.style.display = 'none';
    propsContent.style.display = 'block';
    
    let poly = polygons[selectedPolyIndex];
    selShading.value = poly.shading;
    
    colorsContainer.innerHTML = '';
    if (poly.shading === 'flat') {
        addColorInput('Cor Única', 0, poly.colors[0] || '#00FF00');
    } else {
        // Gouraud
        for (let i = 0; i < poly.vertices.length; i++) {
            addColorInput(`Vértice ${i}`, i, poly.colors[i] || '#00FF00');
        }
    }
}

function addColorInput(label, index, colorVal) {
    let row = document.createElement('div');
    row.className = 'color-row';
    
    let span = document.createElement('span');
    span.textContent = label;
    
    let input = document.createElement('input');
    input.type = 'color';
    input.value = colorVal;
    input.oninput = (e) => {
        let poly = polygons[selectedPolyIndex];
        poly.colors[index] = e.target.value;
        render();
    };
    
    row.appendChild(span);
    row.appendChild(input);
    colorsContainer.appendChild(row);
}

function updateAsm() {
    if (typeof PSXAsmGenerator !== 'undefined') {
        asmOutput.value = PSXAsmGenerator.generate(polygons, centerOrigin, resW, resH);
    }
}

window.onload = init;
