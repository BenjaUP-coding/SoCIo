
%% Software de Corrección de Ionogramas (SoCIo) v2.0
% Versión mejorada
% Autor: Benjamín Urra Pacheco
% Fecha: 2025-10

clear all; close all; clc; %#ok<CLALL>
clear drawrect

%% Variables globales
global i_f SoftName rot current_image pth rec cion pol is_inverted contrast_factor sharpness_factor original_image

%% Configuración inicial
Sversion = '2.0.0';
SoftName = sprintf('SoCIo v. %s', Sversion);
i_f = 1;
rot = 0;  % Inicializar rotación en 0
pth = '';  % Inicializar path
cion = [];
rec = [];
pol = [];
is_inverted = false;
contrast_factor = 1.0;  % Factor de contraste actual
sharpness_factor = 0.0; % Factor de nitidez actual
original_image = [];    % Imagen original sin modificaciones de contraste

%% Crear interfaz gráfica adaptativa
guiF = figure('NumberTitle', 'off', 'MenuBar', 'none', ...
    'WindowState', 'maximized', 'Name', SoftName, ...
    'CloseRequestFcn', @closeGUI);

% Obtener tamaño de pantalla
screenSize = get(0, 'ScreenSize');
screenWidth = screenSize(3);
screenHeight = screenSize(4);

% Calcular dimensiones adaptativas
if screenWidth > 1920
    fontSize = 11;
    buttonHeight = 0.045;
else
    fontSize = 9;
    buttonHeight = 0.05;
end

% Configurar tamaño de fuente predeterminado
set(guiF, 'DefaultUIControlFontSize', fontSize);

%% Crear pestañas
utg = uitabgroup(guiF);
ut1 = uitab(utg, 'Title', 'Cortar y Corregir');

%% Panel principal con imagen original
mainPanel = uipanel(ut1, 'Position', [0.01 0.5 0.83 0.49], ... %changed!!
    'Title', 'Imagen Original', 'FontWeight', 'bold');

Ax = axes(mainPanel, 'Position', [0.05 0.1 0.9 0.85], ...
    'XColor', 'none', 'YColor', 'none', 'Tag', 'axphoto');

viewPanel = uipanel(ut1, 'Position', [0.85 0.45 0.14 0.54], ...
    'Title', 'Visualización', 'FontWeight', 'bold');

% Controles de Zoom
uicontrol(viewPanel, 'Style', 'text', ...
    'Units', 'normalized', 'Position', [0.05 0.88 0.9 0.06], ...
    'String', 'Zoom:', 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center');

btn_zoom_in = uicontrol(viewPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.05 0.80 0.4 0.06], ...
    'String', 'Área', 'Enable', 'off', ...
    'Callback', @(~,~)zoomImage('in'), 'Tag', 'ZoomIn', ...
    'TooltipString', 'Zoom a área seleccionada');

btn_zoom_out = uicontrol(viewPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.55 0.80 0.4 0.06], ...
    'String', '-', 'Enable', 'off', ...
    'Callback', @(~,~)zoomImage('out'), 'Tag', 'ZoomOut', ...
    'TooltipString', 'Alejar zoom');

btn_zoom_fit = uicontrol(viewPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.05 0.72 0.4 0.06], ...
    'String', 'Ajustar', 'Enable', 'off', ...
    'Callback', @(~,~)zoomImage('fit'), 'Tag', 'ZoomFit', ...
    'TooltipString', 'Ajustar vista actual');

btn_zoom_reset = uicontrol(viewPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.55 0.72 0.4 0.06], ...
    'String', 'Reset', 'Enable', 'off', ...
    'Callback', @(~,~)zoomImage('reset'), 'Tag', 'ZoomReset', ...
    'TooltipString', 'Restablecer zoom completo');


% Controles de Contraste
uicontrol(viewPanel, 'Style', 'text', ...
    'Units', 'normalized', 'Position', [0.05 0.61 0.9 0.08], ...
    'String', 'Contraste:', 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center');

btn_contrast_up = uicontrol(viewPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.05 0.54 0.4 0.08], ...
    'String', '+', 'Enable', 'off', ...
    'Callback', @(~,~)adjustContrast('increase'), 'Tag', 'ContrastUp', ...
    'TooltipString', 'Aumentar contraste');

btn_contrast_down = uicontrol(viewPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.55 0.54 0.4 0.08], ...
    'String', '-', 'Enable', 'off', ...
    'Callback', @(~,~)adjustContrast('decrease'), 'Tag', 'ContrastDown', ...
    'TooltipString', 'Disminuir contraste');

btn_contrast_reset = uicontrol(viewPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.05 0.44 0.9 0.08], ...
    'String', 'Reset', 'Enable', 'off', ...
    'Callback', @(~,~)adjustContrast('reset'), 'Tag', 'ContrastReset', ...
    'TooltipString', 'Restablecer contraste original');

% Mostrar valor actual de contraste
contrast_text = uicontrol(viewPanel, 'Style', 'text', ...
    'Units', 'normalized', 'Position', [0.05 0.34 0.9 0.08], ...
    'String', 'Factor: 1.0', 'Tag', 'ContrastValue', ...
    'HorizontalAlignment', 'center', 'FontSize', 8);

% Controles de Nitidez
uicontrol(viewPanel, 'Style', 'text', ...
    'Units', 'normalized', 'Position', [0.05 0.29 0.9 0.08], ...
    'String', 'Nitidez:', 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center');

btn_sharpness_up = uicontrol(viewPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.05 0.22 0.4 0.08], ...
    'String', '+', 'Enable', 'off', ...
    'Callback', @(~,~)adjustSharpness('increase'), 'Tag', 'SharpnessUp', ...
    'TooltipString', 'Aumentar nitidez');

btn_sharpness_down = uicontrol(viewPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.55 0.22 0.4 0.08], ...
    'String', '-', 'Enable', 'off', ...
    'Callback', @(~,~)adjustSharpness('decrease'), 'Tag', 'SharpnessDown', ...
    'TooltipString', 'Disminuir nitidez (suavizar)');

btn_sharpness_reset = uicontrol(viewPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.05 0.12 0.9 0.08], ...
    'String', 'Reset', 'Enable', 'off', ...
    'Callback', @(~,~)adjustSharpness('reset'), 'Tag', 'SharpnessReset', ...
    'TooltipString', 'Restablecer nitidez original');

% Mostrar valor actual de nitidez
sharpness_text = uicontrol(viewPanel, 'Style', 'text', ...
    'Units', 'normalized', 'Position', [0.05 0.02 0.9 0.08], ...
    'String', 'Factor: 0.0', 'Tag', 'SharpnessValue', ...
    'HorizontalAlignment', 'center', 'FontSize', 8);

%% Panel de controles de rotación
rotPanel = uipanel(ut1, 'Position', [0.01 0.35 0.15 0.14], ... %changed!!
    'Title', 'Rotar/Invertir', 'FontWeight', 'bold');

% Botones de rotación
btn_rot_right = uicontrol(rotPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.05 0.6 0.3 0.3], ...
    'String', '↻90°', 'Enable', 'off', ...
    'Callback', @(~,~)rotateImage(-90), 'Tag', 'RotLeft', ...
    'TooltipString', 'Rotar 90° horario');

btn_rot_left = uicontrol(rotPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.4 0.6 0.3 0.3], ...
    'String', '↺90°', 'Enable', 'off', ...
    'Callback', @(~,~)rotateImage(90), 'Tag', 'RotRight', ...
    'TooltipString', 'Rotar 90° antihorario');

% Campo de rotación personalizada
edt_rot = uicontrol(rotPanel, 'Style', 'edit', ...
    'Units', 'normalized', 'Position', [0.75 0.6 0.2 0.3], ...
    'String', '0', 'Tag', 'RotValue', ...
    'TooltipString', 'Ángulo de rotación personalizado');

btn_rot_custom = uicontrol(rotPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.05 0.325 0.45 0.25], ... %Changed
    'String', 'Aplicar Rotación', 'Enable', 'off', ...
    'Callback', @applyCustomRotation, 'Tag', 'RotCustom', ...
    'TooltipString', 'Aplicar rotación personalizada');

% Botones de flip
btn_flip_h = uicontrol(rotPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.05 0.05 0.42 0.25], ...
    'String', 'Flip ↔', 'Enable', 'off', ...
    'Callback', @(~,~)flipImage('horizontal'), 'Tag', 'FlipH', ...
    'TooltipString', 'Voltear horizontalmente');

btn_flip_v = uicontrol(rotPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.53 0.05 0.42 0.25], ...
    'String', 'Flip ↕', 'Enable', 'off', ...
    'Callback', @(~,~)flipImage('vertical'), 'Tag', 'FlipV', ...
    'TooltipString', 'Voltear verticalmente');

btn_invert = uicontrol(rotPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.5 0.325 0.45 0.25], ... 
    'String', 'Invertir Colores', 'Enable', 'off', ...
    'Callback', @invertColors, 'Tag', 'InvertColors', ...
    'TooltipString', 'Invertir colores (negativo/positivo)');

%% Panel de controles principales
controlPanel = uipanel(ut1, 'Position', [0.17 0.35 0.25 0.14], ...
    'Title', 'Controles', 'FontWeight', 'bold');

bt1 = uicontrol(controlPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.05 0.55 0.42 0.4], ...
    'String', 'Seleccionar Foto', 'CallBack', @select_files);

bt2 = uicontrol(controlPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.53 0.55 0.42 0.4], ...
    'String', 'Recortar Ionograma', 'Enable', 'off', ...
    'Callback', @drawrect, 'Tag', 'rec_push', ...
    'TooltipString', 'Click central para confirmar selección');

bt6 = uicontrol(controlPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.05 0.05 0.42 0.4], ...
    'String', 'Limpiar Selección', 'Enable', 'off', ...
    'Callback', @clearSelection, 'Tag', 'clear_sel', ...
    'TooltipString', 'Eliminar recortes actuales');

bt7 = uicontrol(controlPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.53 0.05 0.42 0.4], ...
    'String', 'Restablecer Zoom', 'Enable', 'off', ...
    'Callback', @resetZoom, 'Tag', 'reset_zoom', ...
    'TooltipString', 'Restablecer vista de imagen');

%% Panel de metadatos
metaPanel = uipanel(ut1, 'Position', [0.43 0.35 0.25 0.14], ...
    'Title', 'Metadatos del Ionograma', 'FontWeight', 'bold');

% Estación
annotation(ut1, 'textbox', [0.435 0.41 0.04 0.02], ...
    'String', 'Estación:', 'FitBoxToText', 'on', ...
    'EdgeColor', 'none', 'FontWeight', 'bold');
edt_St = uicontrol(metaPanel, 'Style', 'edit', ...
    'Units', 'normalized', 'Position', [0.05 0.55 0.2 0.35], ...
    'Tag', 'stationname', 'TooltipString', 'Código de estación');

% Fecha
annotation(ut1, 'textbox', [0.51 0.41 0.025 0.02], ...
    'String', 'Año:', 'FitBoxToText', 'on', ...
    'EdgeColor', 'none', 'FontWeight', 'bold');
edt_Yr = uicontrol(metaPanel, 'Style', 'popup', ...
    'Units', 'normalized', 'Position', [0.3 0.55 0.15 0.35], ...
    'String', string(1957:1994), 'Tag', 'yearval');

annotation(ut1, 'textbox', [0.555 0.41 0.025 0.02], ...
    'String', 'Mes:', 'FitBoxToText', 'on', ...
    'EdgeColor', 'none', 'FontWeight', 'bold');
edt_Mth = uicontrol(metaPanel, 'Style', 'popup', ...
    'Units', 'normalized', 'Position', [0.5 0.55 0.15 0.35], ...
    'String', string(1:12), 'Tag', 'monthval');

annotation(ut1, 'textbox', [0.6 0.41 0.025 0.02], ...
    'String', 'Día:', 'FitBoxToText', 'on', ...
    'EdgeColor', 'none', 'FontWeight', 'bold');
edt_Dy = uicontrol(metaPanel, 'Style', 'popup', ...
    'Units', 'normalized', 'Position', [0.7 0.55 0.15 0.35], ...
    'String', string(1:31), 'Tag', 'dayval');

% Hora
annotation(ut1, 'textbox', [0.435 0.365 0.03 0.02], ...
    'String', 'Hora:', 'FitBoxToText', 'on', ...
    'EdgeColor', 'none', 'FontWeight', 'bold');
edt_Hr = uicontrol(metaPanel, 'Style', 'popup', ...
    'Units', 'normalized', 'Position', [0.05 0.05 0.2 0.35], ...
    'String', string(0:23), 'Tag', 'hourval');

annotation(ut1, 'textbox', [0.51 0.365 0.035 0.02], ...
    'String', 'Minuto:', 'FitBoxToText', 'on', ...
    'EdgeColor', 'none', 'FontWeight', 'bold');
edt_Mn = uicontrol(metaPanel, 'Style', 'popup', ...
    'Units', 'normalized', 'Position', [0.3 0.05 0.2 0.35], ...
    'String', string(0:59), 'Tag', 'minuval');

%% Panel de procesamiento
procPanel = uipanel(ut1, 'Position', [0.69 0.35 0.3 0.09], ...
    'Title', 'Procesamiento', 'FontWeight', 'bold');

bt3 = uicontrol(procPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.05 0.55 0.28 0.4], ...
    'String', 'Corregir Ionograma', 'Enable', 'off', ...
    'Callback', @cutpoly, 'Tag', 'fixion', ...
    'TooltipString', 'Seleccionar 4 o 6 puntos para corrección');

bt4 = uicontrol(procPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.37 0.55 0.28 0.4], ...
    'String', 'Guardar Ionograma', 'Enable', 'off', ...
    'Callback', @saveion, 'Tag', 'saveion');

cb1 = uicontrol(procPanel, 'Style', 'checkbox', ...
    'Units', 'normalized', 'Position', [0.69 0.55 0.28 0.4], ...
    'String', 'Pendiente', 'Enable', 'off', ...
    'Tag', 'savepending', ...
    'TooltipString', 'Marcar si requiere análisis adicional');

btn_auto_correct = uicontrol(procPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.05 0.05 0.42 0.4], ...
    'String', 'Auto-Corrección', 'Enable', 'off', ...
    'Callback', @autoCorrect, 'Tag', 'auto_correct', ...
    'TooltipString', 'Corrección automática basada en detección de bordes');

btn_preview = uicontrol(procPanel, 'Style', 'pushbutton', ...
    'Units', 'normalized', 'Position', [0.53 0.05 0.42 0.4], ...
    'String', 'Vista Previa', 'Enable', 'off', ...
    'Callback', @previewCorrection, 'Tag', 'preview', ...
    'TooltipString', 'Previsualizar corrección antes de guardar');

%% Paneles de visualización de resultados
% Panel para ionograma recortado
cropPanel = uipanel(ut1, 'Position', [0.01 0.02 0.32 0.32], ...
    'Title', 'Ionograma Recortado', 'FontWeight', 'bold');
Ax2 = axes(cropPanel, 'Position', [0.05 0.05 0.9 0.9], ...
    'XColor', 'none', 'YColor', 'none', 'Tag', 'axphoto2');

% Panel para ionograma corregido
corrPanel = uipanel(ut1, 'Position', [0.34 0.02 0.32 0.32], ...
    'Title', 'Ionograma Corregido', 'FontWeight', 'bold');
Ax3 = axes(corrPanel, 'Position', [0.05 0.05 0.9 0.9], ...
    'XColor', 'none', 'YColor', 'none', 'Tag', 'axphoto3');

% Panel de información y estado
infoPanel = uipanel(ut1, 'Position', [0.67 0.02 0.32 0.32], ...
    'Title', 'Información y Estado', 'FontWeight', 'bold');

% Lista de información
info_list = uicontrol(infoPanel, 'Style', 'listbox', ...
    'Units', 'normalized', 'Position', [0.05 0.4 0.9 0.55], ...
    'String', {'SoCIo v2.0 iniciado', 'Esperando selección de imagen...'}, ...
    'Tag', 'info_list', 'Max', 2);

% Barra de progreso simulada con texto
prog_text = uicontrol(infoPanel, 'Style', 'text', ...
    'Units', 'normalized', 'Position', [0.05 0.25 0.9 0.1], ...
    'String', 'Estado: Listo', 'Tag', 'status_text', ...
    'HorizontalAlignment', 'left', 'FontWeight', 'bold');

% Estadísticas
stats_text = uicontrol(infoPanel, 'Style', 'text', ...
    'Units', 'normalized', 'Position', [0.05 0.05 0.9 0.15], ...
    'String', sprintf('Ionogramas procesados: 0\nRotación actual: 0°'), ...
    'Tag', 'stats_text', 'HorizontalAlignment', 'left');

%% Funciones principales

function select_files(src, ~)
    global current_image i_f cion pth rot is_inverted contrast_factor original_image sharpness_factor
    
    cion = [];
    src.Enable = 'off';
    updateStatus('Seleccionando imagen...');
    
    % Mantener el path previo si existe
    if isempty(pth)
        [fname, pth] = uigetfile({'*.jpg;*.jpeg;*.png;*.tif;*.tiff', ...
            'Imágenes (*.jpg, *.jpeg, *.png, *.tif, *.tiff)'}, ...
            'Seleccione la fotografía a cortar', 'MultiSelect', 'off');
    else
        old_pth = pth;
        [fname, pth] = uigetfile({'*.jpg;*.jpeg;*.png;*.tif;*.tiff', ...
            'Imágenes (*.jpg, *.jpeg, *.png, *.tif, *.tiff)'}, ...
            'Seleccione la fotografía a cortar', pth, 'MultiSelect', 'off');
    end
    
    if isnumeric(fname)
        if exist('old_pth', 'var')
            pth = old_pth;
        end
        src.Enable = 'on';
        updateStatus('Selección cancelada');
        return
    end
    
    % Cargar imagen
    try
        current_image = imread(fullfile(pth, fname));
        updateInfo(sprintf('Imagen cargada: %s', fname));
        
        % Mostrar imagen
        Ax = findobj('Tag', 'axphoto');
        imagesc(Ax, current_image)
        colormap(Ax, gray)
        title(Ax, fname, 'Interpreter', 'none')
        Ax.XColor = 'none';
        Ax.YColor = 'none';
        Ax.Tag = 'axphoto';
        
        % Habilitar controles
        enableControls(true);
        
        % Resetear rotación
        rot = 0;
        updateRotationDisplay();
        % Resetear inversión
        is_inverted = false;
        % Resetear contraste
        contrast_factor = 1.0;
        % Resetear nitidez
        sharpness_factor = 0.0;
        % Limpiar imagen original
        original_image = [];

        updateRotationDisplay();
        updateStatus('Imagen cargada correctamente');
        
    catch ME
        errordlg(['Error al cargar imagen: ' ME.message], 'Error', 'modal');
        updateStatus('Error al cargar imagen');
    end
    
    src.Enable = 'on';
end

function drawrect(src, ~)
    global rec cion %#ok<*GVMIS>
    
    if isempty(cion)
        cion = 1;
    end
    
    src.Enable = 'off';
    updateStatus(sprintf('Dibujando rectángulo #%d...', cion));
    
    Ax = findobj('Tag', 'axphoto');
    
    % Crear rectángulo interactivo
    rec(cion) = drawrectangle(Ax, 'Label', num2str(cion), ...
        'Color', 'cyan', 'LineWidth', 2);
    
    % Esperar confirmación
    addlistener(rec(cion), 'ROIClicked', @(src, evt)rectangleClicked(src, evt, cion));
    
    updateInfo(sprintf('Rectángulo #%d creado', cion));
    cion = cion + 1;
    
    src.Enable = 'on';
    
    % Habilitar botones de procesamiento
    bt3 = findobj('Tag', 'fixion');
    bt3.Enable = 'on';
    bt4 = findobj('Tag', 'saveion');
    bt4.Enable = 'on';
    cb1 = findobj('Tag', 'savepending');
    cb1.Enable = 'on';
    btn_auto = findobj('Tag', 'auto_correct');
    btn_auto.Enable = 'on';
    btn_preview = findobj('Tag', 'preview');
    btn_preview.Enable = 'on';
    
    updateStatus('Listo para procesar');
end

function rectangleClicked(roi, evt, idx)
    global current_image rot
    
    if strcmp(evt.SelectionType, 'middle') || strcmp(evt.SelectionType, 'double')
        updateStatus('Procesando recorte...');
        
        Ax2 = findobj('Tag', 'axphoto2');
        
        % Obtener vértices del rectángulo
        vs = roi.Vertices;
        rect = [round(vs(1,1)) round(vs(1,2)) ...
                round(vs(3,1)-vs(1,1)) round(vs(3,2)-vs(1,2))];
        
        % Aplicar rotación si es necesario
        img_to_crop = current_image;
        if rot ~= 0
            img_to_crop = imrotate(img_to_crop, rot, 'bilinear');
        end
        
        % Recortar imagen
        try
            Ic = imcrop(img_to_crop, rect);
            imagesc(Ax2, Ic)
            colormap(Ax2, gray)
            title(Ax2, sprintf('Recorte #%d', idx))
            Ax2.XTick = [];
            Ax2.YTick = [];
            %Ax2.XColor = 'none';
            %Ax2.YColor = 'none';
            Ax2.Tag = 'axphoto2';
            
            updateInfo(sprintf('Ionograma #%d recortado', idx));
            updateStatus('Recorte completado');
            
            % Limpiar panel corregido
            Ax3 = findobj('Tag', 'axphoto3');
            cla(Ax3);
            Ax3.Tag = 'axphoto3';
        catch ME
            errordlg(['Error al recortar: ' ME.message], 'Error', 'modal');
            updateStatus('Error en recorte');
        end
    end
end

function cutpoly(src, ~)
    global pol
    
    src.Enable = 'off';
    updateStatus('Seleccione puntos para corrección (4 o 6 puntos)...');
    
    Ax2 = findobj('Tag', 'axphoto2');
    
    if isempty(Ax2.Children) || isempty(findobj(Ax2.Children, 'Type', 'Image'))
        errordlg('Primero debe recortar un ionograma', 'Error', 'modal');
        src.Enable = 'on';
        updateStatus('Error: No hay ionograma recortado');
        return
    end
    
    % Crear polígono para corrección
    pol = drawpolygon(Ax2, 'Color', 'red', 'LineWidth', 2);
    
    % Agregar listener para click
    addlistener(pol, 'ROIClicked', @polygonClicked);
    
    updateInfo('Polígono de corrección creado');
    src.Enable = 'on';
end

function polygonClicked(src, evt)
    global SoftName
    
    if strcmp(evt.SelectionType, 'middle') || strcmp(evt.SelectionType, 'double')
        updateStatus('Aplicando corrección morfológica...');
        
        Ax3 = findobj('Tag', 'axphoto3');
        Ax2 = findobj('Tag', 'axphoto2');
        
        % Obtener imagen del panel recortado
        I_ax = findobj(Ax2.Children, 'Type', 'Image');
        if isempty(I_ax)
            errordlg('No hay imagen para corregir', 'Error', 'modal');
            updateStatus('Error: No hay imagen');
            return
        end
        
        I = I_ax.CData;
        vs = src.Position;
        
        % Ordenar puntos automáticamente
        vs = orderPoints(vs);
        
        try
            % Aplicar transformación según el número de puntos
            I2 = applyTransformation(I, vs);
            
            % Mostrar resultado
            imagesc(Ax3, I2)
            colormap(Ax3, gray)
            title(Ax3, 'Ionograma Corregido')
            Ax3.XTick = [];
            Ax3.YTick = [];
            Ax3.Tag = 'axphoto3';
            
            % Agregar líneas de referencia
            hold(Ax3, 'on');
            yline(Ax3, [150 350 550 750 950], 'y--', 'Alpha', 0.3);
            xline(Ax3, [200 400 600 800 1000], 'y--', 'Alpha', 0.3);
            hold(Ax3, 'off');
            
            updateInfo('Corrección aplicada exitosamente');
            updateStatus('Corrección completada');
            
        catch ME
            errordlg(['Error en corrección: ' ME.message], SoftName, 'modal');
            updateStatus('Error en corrección');
        end
    end
end

function ordered_points = orderPoints(points)
    % Función para ordenar puntos del polígono de manera consistente
    % independientemente del orden de selección
    
    n = size(points, 1);
    
    if n == 4
        % Para 4 puntos, ordenar como rectángulo
        % Encontrar el centroide
        center = mean(points);
        
        % Calcular ángulos desde el centroide
        angles = atan2(points(:,2) - center(2), points(:,1) - center(1));
        
        % Ordenar por ángulo
        [~, idx] = sort(angles);
        ordered_points = points(idx, :);
        
        % Asegurar que comience desde la esquina superior izquierda
        [~, tl_idx] = min(ordered_points(:,1) + ordered_points(:,2));
        ordered_points = circshift(ordered_points, -tl_idx+1, 1);
        
    elseif n == 6
        % Para 6 puntos, ordenar considerando deformación tipo cizalle
        % Separar puntos superiores e inferiores
        [~, y_idx] = sort(points(:,2));
        
        % Los 3 primeros son superiores, los 3 últimos inferiores
        top_points = points(y_idx(1:3), :);
        bottom_points = points(y_idx(4:6), :);
        
        % Ordenar por coordenada x
        [~, top_x_idx] = sort(top_points(:,1));
        [~, bot_x_idx] = sort(bottom_points(:,1));
        
        % Construir orden final
        ordered_points = [top_points(top_x_idx, :); 
                         bottom_points(bot_x_idx([3 2 1]), :)];
    else
        % Mantener orden original si no es 4 o 6 puntos
        ordered_points = points;
    end
end

function I2 = applyTransformation(I, points)
    % Aplicar transformación geométrica según el número de puntos
    
    n = size(points, 1);
    
    % Dimensiones objetivo estándar para ionogramas
    target_width = 1090;
    target_height = 1050;
    
    if n == 4
        % Transformación proyectiva para 4 puntos
        M = points;
        
        % Puntos objetivo (rectángulo perfecto)
        M2 = [1, 1;
              target_width, 1;
              target_width, target_height;
              1, target_height];
        
        % Crear referencia espacial
        ref = imref2d([target_height, target_width]);
        
        % Calcular transformación
        tform = fitgeotrans(M, M2, 'projective');
        
        % Aplicar transformación
        I2 = imwarp(I, tform, 'OutputView', ref, 'FillValues', 255);
        
    elseif n == 6
        % Transformación piecewise linear para 6 puntos
        M = points;
        
        % Calcular punto intermedio basado en la geometría
        xb = round(mean([M(2,1), M(5,1)]));
        
        % Puntos objetivo
        M2 = [1, 1;
              xb, 1;
              target_width, 1;
              target_width, target_height;
              xb, target_height;
              1, target_height];
        
        % Crear referencia espacial
        ref = imref2d([target_height, target_width]);
        
        % Calcular transformación piecewise linear
        tform = fitgeotrans(M, M2, 'pwl');
        
        % Aplicar transformación
        I2 = imwarp(I, tform, 'OutputView', ref, 'FillValues', 255);
        
    else
        error('Número de puntos no soportado: %d. Use 4 o 6 puntos.', n);
    end
end

function saveion(~, ~)
    global SoftName
    
    updateStatus('Preparando para guardar...');
    
    pflg = findobj('Tag', 'savepending');
    
    % Determinar qué imagen guardar
    if pflg.Value
        Ax = findobj('Tag', 'axphoto2');
        Im_ax = findobj(Ax.Children, 'Type', 'Image');
        img_type = 'pendiente';
    else
        Ax = findobj('Tag', 'axphoto3');
        Im_ax = findobj(Ax.Children, 'Type', 'Image');
        img_type = 'corregido';
        
        if isempty(Im_ax)
            uiwait(errordlg('Ionograma no corregido. Si está pendiente, marcar "Pendiente".', ...
                SoftName, 'modal'))
            updateStatus('Error: No hay ionograma para guardar');
            return
        end
    end
    
    % Obtener imagen
    try
        if size(Im_ax.CData, 3) == 3
            I = rgb2gray(Im_ax.CData);
        else
            I = Im_ax.CData;
        end
    catch
        I = im2gray(Im_ax.CData);
    end
    
    % Validar metadatos
    Sh = findobj('Tag', 'stationname');
    if isempty(Sh.String)
        uiwait(errordlg('El campo "Estación" no puede estar vacío.', SoftName, 'modal'))
        updateStatus('Error: Falta información de estación');
        return
    end
    
    % Obtener metadatos
    metadata = getMetadata();
    
    % Generar nombre de archivo
    if pflg.Value
        suffix = 'P';
    elseif metadata.Min == 1
        suffix = (metadata.Min == 1) * 'Z';
    else
        suffix = '';
    end
    
    Ionname = sprintf('%d%02d%02d_%02d%02d00%s', ...
        metadata.Yr, metadata.Mth, metadata.Dy, ...
        metadata.Hr, metadata.Min, suffix);
    
    % Crear ruta de salida
    outpath = fullfile('Analog', metadata.St, ...
        num2str(metadata.Yr), sprintf('%02d', metadata.Mth), ...
        sprintf('%02d', metadata.Dy));
    
    filename = fullfile(outpath,[Ionname '.png']);
    % Verificar si existe
    if exist(filename, 'file')
        answ = questdlg(sprintf('El archivo %s ya existe, ¿desea sobreescribirlo?', ...
            filename), SoftName, 'Sí', 'No', 'No');
        
        if ~strcmp(answ, 'Sí')
            updateStatus('Guardado cancelado');
            return
        end
    end
    disp(filename)
    % Crear directorio si no existe
    if ~exist(outpath, 'dir')
        mkdir(outpath)
    end
    
    % Guardar imagen
    try
        imwrite(I, filename)
        msgbox(sprintf('Ionograma guardado correctamente:\n%s', filename), ...
            SoftName, 'modal');
        updateInfo(sprintf('Guardado: %s (%s)', Ionname, img_type));
        updateProcessedCount();
        
        if pflg.Value
            pflg.Value = 0;
        end
        
        updateStatus('Ionograma guardado exitosamente');
        
    catch ME
        errordlg(['Error al guardar: ' ME.message], SoftName, 'modal');
        updateStatus('Error al guardar');
    end
end

function metadata = getMetadata()
    % Obtener todos los metadatos
    Sh = findobj('Tag', 'stationname');
    Yh = findobj('Tag', 'yearval');
    Mh = findobj('Tag', 'monthval');
    Dh = findobj('Tag', 'dayval');
    Hh = findobj('Tag', 'hourval');
    mh = findobj('Tag', 'minuval');
    
    metadata.St = Sh.String;
    metadata.Yr = str2double(Yh.String{Yh.Value});
    metadata.Mth = str2double(Mh.String{Mh.Value});
    metadata.Dy = str2double(Dh.String{Dh.Value});
    metadata.Hr = str2double(Hh.String{Hh.Value});
    metadata.Min = str2double(mh.String{mh.Value});
end

function rotateImage(angle)
    % Rotar imagen por un ángulo específico
    global current_image rot
    
    if isempty(current_image)
        updateStatus('No hay imagen cargada');
        return
    end
    
    % Verificar que current_image sea válida
    if ~isnumeric(current_image) || ndims(current_image) < 2
        updateStatus('Error: Imagen no válida');
        return
    end

    updateStatus(sprintf('Rotando imagen %d°...', angle));
    
    % Actualizar ángulo de rotación
    rot = mod(rot + angle, 360);
    
    % Aplicar rotación
    Ax = findobj('Tag', 'axphoto');
    rotated_img = imrotate(current_image, rot, 'bilinear');
    
    % Actualizar visualización
    %disp('Rotated es:')
    %disp(rotated_img)
    imagesc(Ax, rotated_img);
    colormap(Ax, gray);
    Ax.XColor = 'none';
    Ax.YColor = 'none';
    Ax.Tag = 'axphoto';
    
    updateRotationDisplay();
    updateStatus('Rotación aplicada');
    
    % Limpiar paneles de resultado
    clearResultPanels();
end

function applyCustomRotation(~, ~)
    % Aplicar rotación personalizada
    global current_image rot
    
    if isempty(current_image)
        return
    end
    
    edt_rot = findobj('Tag', 'RotValue');
    
    try
        custom_angle = str2double(edt_rot.String);
        
        if isnan(custom_angle)
            errordlg('Ingrese un valor numérico válido', 'Error', 'modal');
            return
        end
        
        % Aplicar rotación
        rot = mod(custom_angle, 360);
        
        Ax = findobj('Tag', 'axphoto');
        rotated_img = imrotate(current_image, rot, 'bilinear');
        
        imagesc(Ax, rotated_img);
        colormap(Ax, gray);
        Ax.XColor = 'none';
        Ax.YColor = 'none';
        Ax.Tag = 'axphoto';
        
        updateRotationDisplay();
        updateStatus(sprintf('Rotación personalizada aplicada: %.1f°', rot));
        
        % Limpiar paneles de resultado
        clearResultPanels();
        
    catch ME
        errordlg(['Error en rotación: ' ME.message], 'Error', 'modal');
    end
end

function clearSelection(~, ~)
    % Limpiar todas las selecciones de rectángulos
    global rec cion
    
    updateStatus('Limpiando selecciones...');
    
    % Eliminar todos los rectángulos
    if ~isempty(rec)
        for i = 1:length(rec)
            if isvalid(rec(i))
                delete(rec(i));
            end
        end
    end
    
    rec = [];
    cion = [];
    
    % Limpiar paneles de resultado
    clearResultPanels();
    
    updateInfo('Selecciones eliminadas');
    updateStatus('Listo');
end

function flipImage(direction)
    % Voltear imagen horizontal o verticalmente según la orientación visual actual
    global current_image rot
    
    if isempty(current_image)
        return
    end
    
    updateStatus(sprintf('Aplicando flip %s...', direction));
    
    try
        % Ajustar el tipo de flip según la rotación actual para mantener 
        % coherencia visual con la orientación mostrada
        actual_flip = getActualFlipDirection(direction, rot);
        
        % Aplicar flip según la dirección calculada
        switch actual_flip
            case 'horizontal'
                current_image = fliplr(current_image);
                updateInfo(sprintf('Flip %s aplicado (interno: horizontal)', direction));
            case 'vertical'
                current_image = flipud(current_image);
                updateInfo(sprintf('Flip %s aplicado (interno: vertical)', direction));
        end
        
        % Actualizar visualización
        Ax = findobj('Tag', 'axphoto');
        
        % Aplicar rotación actual si existe
        if rot ~= 0
            display_img = imrotate(current_image, rot, 'bilinear');
        else
            display_img = current_image;
        end
        
        imagesc(Ax, display_img);
        colormap(Ax, gray);
        Ax.XColor = 'none';
        Ax.YColor = 'none';
        Ax.Tag = 'axphoto';
        
        updateStatus(sprintf('Flip %s aplicado', direction));
        
        % Limpiar paneles de resultado
        clearResultPanels();
        
    catch ME
        errordlg(['Error en flip: ' ME.message], 'Error', 'modal');
        updateStatus('Error en flip');
    end
end

function actual_flip = getActualFlipDirection(requested_direction, rotation)
    % Determinar el flip real a aplicar según la rotación actual
    % para mantener coherencia visual
    
    % Normalizar rotación a 0-360°
    rotation = mod(rotation, 360);
    
    % Determinar el flip real según la rotación
    switch rotation
        case 0
            % Sin rotación: flip normal
            if strcmp(requested_direction, 'horizontal')
                actual_flip = 'horizontal';
            else
                actual_flip = 'vertical';
            end
            
        case 90
            % Rotado 90° horario: intercambiar direcciones
            if strcmp(requested_direction, 'horizontal')
                actual_flip = 'vertical';
            else
                actual_flip = 'horizontal';
            end
            
        case 180
            % Rotado 180°: flip normal (pero imagen ya volteada)
            if strcmp(requested_direction, 'horizontal')
                actual_flip = 'horizontal';
            else
                actual_flip = 'vertical';
            end
            
        case 270
            % Rotado 270° horario (o -90°): intercambiar direcciones
            if strcmp(requested_direction, 'horizontal')
                actual_flip = 'vertical';
            else
                actual_flip = 'horizontal';
            end
            
        otherwise
            % Para rotaciones personalizadas, usar lógica simplificada
            if abs(mod(rotation + 45, 180) - 90) < 45
                % Rotación cercana a 90° o 270°: intercambiar
                if strcmp(requested_direction, 'horizontal')
                    actual_flip = 'vertical';
                else
                    actual_flip = 'horizontal';
                end
            else
                % Rotación cercana a 0° o 180°: mantener
                if strcmp(requested_direction, 'horizontal')
                    actual_flip = 'horizontal';
                else
                    actual_flip = 'vertical';
                end
            end
    end
end

function invertColors(~, ~)
    % Invertir colores de la imagen (negativo)
    global current_image is_inverted
    
    if isempty(current_image)
        return
    end
    
    updateStatus('Invirtiendo colores...');
    
    try
        % Invertir la imagen
        if isa(current_image, 'uint8')
            current_image = 255 - current_image;
        elseif isa(current_image, 'uint16')
            current_image = 65535 - current_image;
        else
            % Para imágenes en punto flotante
            current_image = 1 - current_image;
        end
        
        % Cambiar estado
        is_inverted = ~is_inverted;
        
        % Actualizar visualización
        Ax = findobj('Tag', 'axphoto');
        
        % Aplicar rotación actual si existe
        global rot
        if rot ~= 0
            display_img = imrotate(current_image, rot, 'bilinear');
        else
            display_img = current_image;
        end
        
        imagesc(Ax, display_img);
        colormap(Ax, gray);
        Ax.XColor = 'none';
        Ax.YColor = 'none';
        Ax.Tag = 'axphoto';
        
        % Actualizar mensaje
        if is_inverted
            updateInfo('Colores invertidos (negativo)');
            updateStatus('Negativo aplicado');
        else
            updateInfo('Colores restaurados (positivo)');
            updateStatus('Positivo restaurado');
        end
        
        % Limpiar paneles de resultado
        clearResultPanels();
        
    catch ME
        errordlg(['Error al invertir colores: ' ME.message], 'Error', 'modal');
        updateStatus('Error en inversión de colores');
    end
end

function zoomImage(action)
    % Controlar zoom de la imagen principal con selección de área
    Ax = findobj('Tag', 'axphoto');
    
    if isempty(Ax) || isempty(Ax.Children)
        return
    end
    
    switch action
        case 'in'
            % Usar zoom interactivo de MATLAB sin callback personalizado
            updateStatus('Seleccione área para zoom (clic y arrastrar)');
            
            % Simplemente habilitar zoom sin callbacks personalizados
            zoom_handle = zoom(Ax);
            zoom_handle.Direction = 'in';
            zoom_handle.Motion = 'both';
            zoom_handle.Enable = 'on';
            
            % Usar timer para detectar cuando termine el zoom (alternativa segura)
            t = timer('Period', 0.5, 'ExecutionMode', 'fixedRate', ...
                     'TimerFcn', @(~,~)checkZoomStatus(zoom_handle));
            start(t);
            
        case 'out'
            % Zoom out gradual
            current_xlim = xlim(Ax);
            current_ylim = ylim(Ax);
            
            % Calcular nuevo rango (zoom out)
            x_center = mean(current_xlim);
            y_center = mean(current_ylim);
            x_range = diff(current_xlim) * 1.4;  % Aumentar 40%
            y_range = diff(current_ylim) * 1.4;
            
            xlim(Ax, [x_center - x_range/2, x_center + x_range/2]);
            ylim(Ax, [y_center - y_range/2, y_center + y_range/2]);
            
            updateStatus('Zoom disminuido');
            
        case 'fit'
            % Ajustar imagen manteniendo proporciones
            axis(Ax, 'image');
            updateStatus('Vista ajustada');
            
        case 'reset'
            % Reset completo del zoom
            zoom(Ax,'out')
            zoom(Ax, 'off');  % Asegurar que zoom esté deshabilitado
            axis(Ax, 'normal');
            updateStatus('Zoom restablecido completamente');
    end
end

function checkZoomStatus(zoom_handle)
    % Verificar si el zoom ha terminado de forma segura
    persistent timer_obj
    
    if isempty(timer_obj)
        timer_obj = timerfind('Name', 'ZoomChecker');
        if isempty(timer_obj)
            return;
        end
    end
    
    try
        if strcmp(zoom_handle.Enable, 'off')
            % El zoom se desactivó, actualizar status
            updateStatus('Zoom aplicado');
            stop(timer_obj);
            delete(timer_obj);
            timer_obj = [];
        end
    catch
        % Si hay error, limpiar timer
        if ~isempty(timer_obj) && isvalid(timer_obj)
            stop(timer_obj);
            delete(timer_obj);
            timer_obj = [];
        end
    end
end

function adjustContrast(action)
    % Ajustar contraste de la imagen usando imadjust mejorado
    global current_image original_image contrast_factor rot
    
    if isempty(current_image)
        return
    end
    
    % Bloquear botones durante procesamiento
    setContrastButtonsEnabled(false);
    updateStatus('Ajustando contraste...');
    
    try
        % Guardar imagen original en la primera modificación
        if isempty(original_image)
            original_image = current_image;
        end
        
        switch action
            case 'increase'
                contrast_factor = min(contrast_factor + 0.2, 3.0);  % Máximo 3.0
                
            case 'decrease'
                contrast_factor = max(contrast_factor - 0.2, 0.2);  % Mínimo 0.2
                
            case 'reset'
                contrast_factor = 1.0;
                current_image = original_image;
                updateContrastDisplay();
                refreshImageDisplay();
                updateStatus('Contraste restablecido');
                setContrastButtonsEnabled(true);
                return
        end
        
        % Aplicar ajuste de contraste mejorado
        if contrast_factor ~= 1.0
            current_image = enhancedContrastAdjust(original_image, contrast_factor);
        else
            current_image = original_image;
        end
        
        % Actualizar visualización
        refreshImageDisplay();
        updateContrastDisplay();
        setContrastButtonsEnabled(true);
        updateStatus(sprintf('Contraste ajustado: %.1f', contrast_factor));
        
    catch ME
        errordlg(['Error al ajustar contraste: ' ME.message], 'Error', 'modal');
        updateStatus('Error en ajuste de contraste');
    finally
        setContrastButtonsEnabled(true);
    end
end

function output_image = enhancedContrastAdjust(input_image, factor)
    % Ajuste de contraste mejorado usando percentiles y imadjust
    
    if factor == 1.0
        output_image = input_image;
        return;
    end
    
    % Normalizar imagen a double [0,1] para procesamiento
    if isa(input_image, 'uint8')
        img_work = double(input_image) / 255.0;
        is_uint8 = true;
    elseif isa(input_image, 'uint16')
        img_work = double(input_image) / 65535.0;
        is_uint8 = false;
    else
        img_work = double(input_image);
        is_uint8 = true; % Asumir uint8 por defecto
    end
    
    % Calcular percentiles para encontrar rango real de datos
    % Esto ayuda a ignorar valores extremos y aumentar diferenciación
    if factor > 1.0
        % Aumentar contraste: usar percentiles más agresivos
        low_percentile = min(2.0 / factor, 5.0);  % Entre 0.67% y 5%
        high_percentile = 100 - low_percentile;
        
        low_in = double(prctile(img_work(:), low_percentile));
        high_in = double(prctile(img_work(:), high_percentile));
        
        % Asegurar que hay diferencia mínima
        if (high_in - low_in) < 0.1
            low_in = max(0, low_in - 0.05);
            high_in = min(1, high_in + 0.05);
        end
        
        % Expandir al rango completo de salida
        low_out = 0.0;
        high_out = 1.0;
        
        % Gamma para ajustar la curva (realza medios tonos)
        gamma = 0.9 + (factor - 1) * 0.1;  % Ligeramente < 1 para realzar
        
    else
        % Disminuir contraste: mantener entrada completa, comprimir salida
        low_in = 0.0;
        high_in = 1.0;
        
        margin = 0.15 * (1 - factor);
        low_out = margin;
        high_out = 1.0 - margin;
        
        gamma = 1.0;
    end
    
    try
        % Aplicar imadjust con los parámetros calculados
        output_image = imadjust(img_work, [low_in high_in], [low_out high_out], gamma);
        
        % Convertir de vuelta al tipo original
        if is_uint8
            output_image = uint8(output_image * 255);
        else
            output_image = uint16(output_image * 65535);
        end
        
    catch ME
        warning(ME.identifier,'Error en imadjust: %s. Usando método alternativo.', ME.message);
        output_image = simpleContrastAdjust(input_image, factor);
    end
end

function output_image = simpleContrastAdjust(input_image, factor)
    % Método alternativo ultra-simple (para casos edge)
    
    % Convertir a double solo temporalmente para cálculo
    if isa(input_image, 'uint8')
        img_double = double(input_image) / 255.0;
        max_val = 255;
        output_class = @uint8;
    elseif isa(input_image, 'uint16')
        img_double = double(input_image) / 65535.0;
        max_val = 65535;
        output_class = @uint16;
    else
        img_double = double(input_image);
        max_val = 1;
        output_class = @double;
    end
    
    % Ajuste simple: (pixel - 0.5) * factor + 0.5
    img_adjusted = (img_double - 0.5) * factor + 0.5;
    
    % Clipping
    img_adjusted = max(0, min(1, img_adjusted));
    
    % Convertir de vuelta
    output_image = output_class(img_adjusted * max_val);
end

function setContrastButtonsEnabled(enabled)
    % Habilitar/deshabilitar botones de contraste
    contrast_tags = {'ContrastUp', 'ContrastDown', 'ContrastReset'};
    
    enable_str = 'off';
    if enabled
        enable_str = 'on';
    end
    
    for i = 1:length(contrast_tags)
        btn = findobj('Tag', contrast_tags{i});
        if ~isempty(btn)
            btn.Enable = enable_str;
        end
    end
    
    % Forzar actualización de la interfaz
    drawnow;
end

function updateContrastDisplay()
    % Actualizar el texto que muestra el factor de contraste
    global contrast_factor
    
    contrast_text = findobj('Tag', 'ContrastValue');
    if ~isempty(contrast_text)
        contrast_text.String = sprintf('Factor: %.1f', contrast_factor);
        drawnow;  % Actualizar inmediatamente
    end
end

function adjustSharpness(action)
    % Ajustar nitidez de la imagen
    global current_image original_image sharpness_factor rot
    
    if isempty(current_image)
        return
    end
    
    % Inicializar sharpness_factor si no existe
    if ~exist('sharpness_factor', 'var') || isempty(sharpness_factor)
        sharpness_factor = 0.0;
    end
    
    setSharpnessButtonsEnabled(false);
    updateStatus('Ajustando nitidez...');
    
    try
        % Guardar imagen original
        if isempty(original_image)
            original_image = current_image;
        end
        
        switch action
            case 'increase'
                sharpness_factor = min(sharpness_factor + 0.5, 3.0);
                
            case 'decrease'
                sharpness_factor = max(sharpness_factor - 0.5, -1.0);
                
            case 'reset'
                sharpness_factor = 0.0;
                current_image = original_image;
                updateSharpnessDisplay();
                refreshImageDisplay();
                updateStatus('Nitidez restablecida');
                setSharpnessButtonsEnabled(true);
                return
        end
        
        % Aplicar nitidez
        if abs(sharpness_factor) > 0.01
            current_image = applySharpness(original_image, sharpness_factor);
        else
            current_image = original_image;
        end
        
        refreshImageDisplay();
        updateSharpnessDisplay();
        setSharpnessButtonsEnabled(true);
        updateStatus(sprintf('Nitidez ajustada: %.1f', sharpness_factor));
        
    catch ME
        errordlg(['Error al ajustar nitidez: ' ME.message], 'Error', 'modal');
        updateStatus('Error en ajuste de nitidez');
    finally
        setSharpnessButtonsEnabled(true);
    end
end

function output_image = applySharpness(input_image, factor)
    % Aplicar filtro de nitidez usando unsharp masking
    
    if abs(factor) < 0.01
        output_image = input_image;
        return;
    end
    
    % Normalizar para procesamiento
    if isa(input_image, 'uint8')
        img_work = double(input_image) / 255.0;
        max_val = 255;
        output_class = @uint8;
    elseif isa(input_image, 'uint16')
        img_work = double(input_image) / 65535.0;
        max_val = 65535;
        output_class = @uint16;
    else
        img_work = double(input_image);
        max_val = 1;
        output_class = @double;
    end
    
    if factor > 0
        % Aumentar nitidez con unsharp masking
        % Crear filtro gaussiano para suavizado
        sigma = 1.0;  % Radio del filtro
        h_size = ceil(3 * sigma) * 2 + 1;
        h = fspecial('gaussian', h_size, sigma);
        
        % Imagen suavizada
        img_smooth = imfilter(img_work, h, 'replicate');
        
        % Máscara de detalles (diferencia)
        detail_mask = img_work - img_smooth;
        
        % Agregar detalles amplificados
        amount = factor;  % Factor de amplificación
        img_sharp = img_work + amount * detail_mask;
        
    else
        % Suavizar imagen (factor negativo)
        sigma = abs(factor) * 1.5;
        h_size = ceil(3 * sigma) * 2 + 1;
        h = fspecial('gaussian', h_size, sigma);
        img_sharp = imfilter(img_work, h, 'replicate');
    end
    
    % Clip y convertir
    img_sharp = max(0, min(1, img_sharp));
    output_image = output_class(img_sharp * max_val);
end

function setSharpnessButtonsEnabled(enabled)
    % Habilitar/deshabilitar botones de nitidez
    sharpness_tags = {'SharpnessUp', 'SharpnessDown', 'SharpnessReset'};
    
    enable_str = 'off';
    if enabled
        enable_str = 'on';
    end
    
    for i = 1:length(sharpness_tags)
        btn = findobj('Tag', sharpness_tags{i});
        if ~isempty(btn)
            btn.Enable = enable_str;
        end
    end
    
    drawnow;
end

function updateSharpnessDisplay()
    % Actualizar display del factor de nitidez
    global sharpness_factor
    
    if ~exist('sharpness_factor', 'var')
        sharpness_factor = 0.0;
    end
    
    sharpness_text = findobj('Tag', 'SharpnessValue');
    if ~isempty(sharpness_text)
        sharpness_text.String = sprintf('Factor: %.1f', sharpness_factor);
        drawnow;
    end
end

function refreshImageDisplay()
    % Actualizar la visualización de la imagen con rotación actual (optimizado)
    global current_image rot
    
    Ax = findobj('Tag', 'axphoto');
    
    % Preparar imagen para mostrar
    if rot ~= 0
        display_img = imrotate(current_image, rot, 'bilinear');
    else
        display_img = current_image;
    end
    
    % Actualizar solo los datos de la imagen existente (más rápido)
    img_handle = findobj(Ax.Children, 'Type', 'Image');
    if ~isempty(img_handle)
        % Actualizar datos existentes (más rápido que recrear)
        img_handle.CData = display_img;
    else
        % Si no existe imagen, crearla
        imagesc(Ax, display_img);
        colormap(Ax, gray);
        Ax.XColor = 'none';
        Ax.YColor = 'none';
        Ax.Tag = 'axphoto';
    end
    
    % Limpiar paneles de resultado ya que cambió la imagen base
    clearResultPanels();
    
    % Forzar actualización
    drawnow;
end

function clearResultPanels()
    % Limpiar paneles de ionograma recortado y corregido
    Ax2 = findobj('Tag', 'axphoto2');
    Ax3 = findobj('Tag', 'axphoto3');
    
    cla(Ax2);
    cla(Ax3);
    Ax2.Tag = 'axphoto2';
    Ax3.Tag = 'axphoto3';
    
    title(Ax2, '');
    title(Ax3, '');
end

function resetZoom(~, ~)
    % Restablecer zoom y posición de la imagen
    Ax = findobj('Tag', 'axphoto');
    
    zoom(Ax, 'out');
    zoom(Ax, 'reset');
    
    updateStatus('Zoom restablecido');
end

function autoCorrect(~, ~)
    % Corrección automática basada en detección de bordes
    updateStatus('Aplicando corrección automática...');
    
    Ax2 = findobj('Tag', 'axphoto2');
    I_ax = findobj(Ax2.Children, 'Type', 'Image');
    
    if isempty(I_ax)
        errordlg('Primero debe recortar un ionograma', 'Error', 'modal');
        updateStatus('Error: No hay ionograma recortado');
        return
    end
    
    try
        I = I_ax.CData;
        
        % Preprocesar imagen
        if size(I, 3) == 3
            I_gray = rgb2gray(I);
        else
            I_gray = I;
        end
        
        % Detectar bordes
        edges = edge(I_gray, 'canny');
        
        % Detectar líneas con transformada de Hough
        [H, theta, rho] = hough(edges);
        peaks = houghpeaks(H, 4, 'threshold', ceil(0.3*max(H(:))));
        lines = houghlines(edges, theta, rho, peaks, ...
            'FillGap', 20, 'MinLength', 40);
        
        if length(lines) >= 4
            % Extraer puntos de las esquinas detectadas
            corners = detectCorners(lines, size(I_gray));
            
            % Aplicar transformación
            if ~isempty(corners) && size(corners, 1) == 4
                I2 = applyTransformation(I, corners);
                
                % Mostrar resultado
                Ax3 = findobj('Tag', 'axphoto3');
                imagesc(Ax3, I2)
                colormap(Ax3, gray)
                title(Ax3, 'Corrección Automática')
                Ax3.XTick = [];
                Ax3.YTick = [];
                %Ax3.XColor = 'none';
                %Ax3.YColor = 'none';
                Ax3.Tag = 'axphoto3';
                
                % Agregar líneas de referencia
                hold(Ax3, 'on');
                yline(Ax3, [150 350 550 750 950], 'y--', 'Alpha', 0.3);
                xline(Ax3, [200 400 600 800 1000], 'y--', 'Alpha', 0.3);
                hold(Ax3, 'off');
                
                updateInfo('Corrección automática completada');
                updateStatus('Corrección automática exitosa');
            else
                msgbox('No se pudieron detectar suficientes esquinas. Use corrección manual.', ...
                    'Información', 'modal');
                updateStatus('Corrección automática falló - use manual');
            end
        else
            msgbox('No se detectaron suficientes líneas. Use corrección manual.', ...
                'Información', 'modal');
            updateStatus('Corrección automática falló - use manual');
        end
        
    catch ME
        errordlg(['Error en corrección automática: ' ME.message], 'Error', 'modal');
        updateStatus('Error en corrección automática');
    end
end

function corners = detectCorners(lines, img_size)
    % Detectar esquinas a partir de líneas de Hough
    corners = [];
    
    if length(lines) < 4
        return
    end
    
    % Encontrar intersecciones de líneas para obtener esquinas
    intersections = [];
    for i = 1:length(lines)-1
        for j = i+1:length(lines)
            pt = lineIntersection(lines(i), lines(j));
            if ~isempty(pt) && pt(1) > 0 && pt(1) <= img_size(2) && ...
               pt(2) > 0 && pt(2) <= img_size(1)
                intersections = [intersections; pt];
            end
        end
    end
    
    if size(intersections, 1) >= 4
        % Seleccionar las 4 esquinas más extremas
        [~, idx] = sort(intersections(:,1) + intersections(:,2));
        tl = intersections(idx(1), :);  % Top-left
        
        [~, idx] = sort(intersections(:,1) - intersections(:,2));
        tr = intersections(idx(end), :);  % Top-right
        
        [~, idx] = sort(intersections(:,2) - intersections(:,1));
        bl = intersections(idx(end), :);  % Bottom-left
        
        [~, idx] = sort(intersections(:,1) + intersections(:,2));
        br = intersections(idx(end), :);  % Bottom-right
        
        corners = [tl; tr; br; bl];
    end
end

function pt = lineIntersection(line1, line2)
    % Calcular intersección de dos líneas
    pt = [];
    
    % Convertir líneas a forma paramétrica
    x1 = [line1.point1(1), line1.point2(1)];
    y1 = [line1.point1(2), line1.point2(2)];
    x2 = [line2.point1(1), line2.point2(1)];
    y2 = [line2.point1(2), line2.point2(2)];
    
    % Calcular intersección
    denom = (x1(1)-x1(2))*(y2(1)-y2(2)) - (y1(1)-y1(2))*(x2(1)-x2(2));
    
    if abs(denom) > eps
        t = ((x1(1)-x2(1))*(y2(1)-y2(2)) - (y1(1)-y2(1))*(x2(1)-x2(2))) / denom;
        
        if t >= -0.1 && t <= 1.1  % Permitir pequeña extensión
            pt = [x1(1) + t*(x1(2)-x1(1)), y1(1) + t*(y1(2)-y1(1))];
        end
    end
end

function previewCorrection(~, ~)
    % Vista previa de la corrección antes de guardar
    global SoftName
    
    Ax3 = findobj('Tag', 'axphoto3');
    Im_ax = findobj(Ax3.Children, 'Type', 'Image');
    
    if isempty(Im_ax)
        Ax2 = findobj('Tag', 'axphoto2');
        Im_ax = findobj(Ax2.Children, 'Type', 'Image');
        
        if isempty(Im_ax)
            errordlg('No hay ionograma para previsualizar', SoftName, 'modal');
            return
        end
    end
    
    % Crear figura de vista previa
    fig_preview = figure('Name', 'Vista Previa - SoCIo', ...
        'NumberTitle', 'off', 'WindowStyle', 'modal', ...
        'Position', [100 100 800 600]);
    
    ax_preview = axes(fig_preview);
    imagesc(ax_preview, Im_ax.CData);
    colormap(ax_preview, gray);
    title(ax_preview, 'Vista Previa del Ionograma');
    axis(ax_preview, 'image');
    
    % Agregar líneas de referencia
    hold(ax_preview, 'on');
    yline(ax_preview, [150 350 550 750 950], 'y--', 'Alpha', 0.3);
    xline(ax_preview, [200 400 600 800 1000], 'y--', 'Alpha', 0.3);
    hold(ax_preview, 'off');
    
    % Agregar información
    metadata = getMetadata();
    info_str = sprintf('Estación: %s | Fecha: %04d-%02d-%02d | Hora: %02d:%02d', ...
        metadata.St, metadata.Yr, metadata.Mth, metadata.Dy, ...
        metadata.Hr, metadata.Min);
    
    annotation(fig_preview, 'textbox', [0.1 0.02 0.8 0.05], ...
        'String', info_str, 'HorizontalAlignment', 'center', ...
        'EdgeColor', 'none', 'FontWeight', 'bold');
    
    updateStatus('Vista previa abierta');
end

function enableControls(enable)
    % Habilitar o deshabilitar controles según el estado
    tags = {'RotLeft', 'RotRight', 'RotCustom', 'FlipH', 'FlipV', 'InvertColors', ...
            'ZoomIn', 'ZoomOut', 'ZoomFit', 'ZoomReset', 'ContrastUp', 'ContrastDown', 'ContrastReset', ...
            'SharpnessUp', 'SharpnessDown', 'SharpnessReset', ...
            'rec_push', 'clear_sel', 'reset_zoom'};
    
    for i = 1:length(tags)
        ctrl = findobj('Tag', tags{i});
        if ~isempty(ctrl)
            if enable
                ctrl.Enable = 'on';
            else
                ctrl.Enable = 'off';
            end
        end
    end
end

function updateStatus(msg)
    % Actualizar mensaje de estado
    status_text = findobj('Tag', 'status_text');
    
    if ~isempty(status_text)
        status_text.String = sprintf('Estado: %s', msg);
        drawnow;
    end
end

function updateInfo(msg)
    % Agregar mensaje a la lista de información
    info_list = findobj('Tag', 'info_list');
    if ~isempty(info_list)
        current_msgs = info_list.String;
        if ischar(current_msgs)
            current_msgs = {current_msgs};
        end
        
        % Agregar timestamp
        timestamp = datestr(now, 'HH:MM:SS');
        new_msg = sprintf('[%s] %s', timestamp, msg);
        
        % Limitar a últimos 10 mensajes
        current_msgs = [current_msgs; {new_msg}];
        if length(current_msgs) > 10
            current_msgs = current_msgs(end-9:end);
        end
        
        info_list.String = current_msgs;
        info_list.Value = length(current_msgs);
        drawnow;
    end
end

function updateRotationDisplay()
    % Actualizar visualización del ángulo de rotación
    global rot
    
    edt_rot = findobj('Tag', 'RotValue');
    if ~isempty(edt_rot)
        edt_rot.String = num2str(rot);
    end
    
    stats_text = findobj('Tag', 'stats_text');
    if ~isempty(stats_text)
        current_text = stats_text.String;
        lines = string(current_text);
        if length(lines) >= 2
            lines{2} = sprintf('Rotación actual: %d°', rot);
            stats_text.String = strjoin(lines, '\n');
        end
    end
end

function updateProcessedCount()
    % Actualizar contador de ionogramas procesados
    stats_text = findobj('Tag', 'stats_text');
    if ~isempty(stats_text)
        current_text = stats_text.String;
        lines = string(current_text);
        
        % Extraer número actual
        if contains(lines{1}, 'procesados:')
            parts = strsplit(lines{1}, ':');
            current_count = str2double(strtrim(parts{2}));
            if isnan(current_count)
                current_count = 0;
            end
            current_count = current_count + 1;
            lines{1} = sprintf('Ionogramas procesados: %d', current_count);
            stats_text.String = strjoin(lines, '\n');
        end
    end
end

function cleanupTimers()
    % Limpiar cualquier timer que pueda estar corriendo
    try
        t = timerfind('Name', 'ZoomChecker');
        if ~isempty(t)
            stop(t);
            delete(t);
        end
        
        % Limpiar todos los timers sin nombre
        all_timers = timerfind;
        for i = 1:length(all_timers)
            if strcmp(get(all_timers(i), 'Running'), 'on')
                stop(all_timers(i));
                delete(all_timers(i));
            end
        end
    catch
        % Ignorar errores de limpieza
    end
end

function closeGUI(src, ~)
    % Función para cerrar la GUI de manera ordenada
    global rec pol
    
    % Limpiar timers
    cleanupTimers();

    % Limpiar objetos ROI
    try
        if ~isempty(rec)
            for i = 1:length(rec)
                if isvalid(rec(i))
                    delete(rec(i));
                end
            end
        end
    catch
        disp('Algo salió mal. No sé qué, pero salió mal. Saliendo igual...')
    end

    if ~isempty(pol) && isvalid(pol)
        delete(pol);
    end
    
    % Cerrar figura
    delete(src);
end

%% Fin del script
