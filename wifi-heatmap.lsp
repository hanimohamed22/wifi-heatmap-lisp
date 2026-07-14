;; ============================================================================
;; WiFi Heat Map Generator for AutoCAD with DCL Dialog
;; نظام توزيع خريطة الحرارة للواي فاي
;; ============================================================================

;; Global Variables
(setq WHM:DCL-LOADED nil)
(setq WHM:FREQUENCIES (list 
  (list "2.4 GHz" 2400)
  (list "5 GHz" 5000)
))

(setq WHM:WALL-TYPES (list
  (list "خرسانة" 15)      ;; Attenuation dB/m
  (list "طوب" 8)
  (list "جبس" 3)
  (list "معادن" 25)
  (list "زجاج" 2)
))

;; ============================================================================
;; Load DCL File
;; ============================================================================

(defun WHM:LOAD-DCL (/ dcl-id)
  (if (not WHM:DCL-LOADED)
    (progn
      ;; Get the directory of this LSP file
      (setq dcl-path "wifi-heatmap.dcl")
      
      ;; Try to load DCL
      (if (findfile dcl-path)
        (progn
          (setq dcl-id (load_dialog dcl-path))
          (if (>= dcl-id 0)
            (progn
              (setq WHM:DCL-LOADED t)
              (princ "\n✓ DCL تم تحميله بنجاح")
            )
            (princ "\n✗ خطأ: لم يتم تحميل DCL")
          )
        )
        (progn
          (princ "\n✗ خطأ: لم يتم العثور على ملف wifi-heatmap.dcl")
          (princ "\n  تأكد من وضع الملف في نفس المجلد!")
        )
      )
    )
  )
  dcl-id
)

;; ============================================================================
;; Main Function - Display DCL Dialog
;; ============================================================================

(defun C:WHM (/ dcl-id freq-choice wall-choice wifi-count boundary ap-list)
  (princ "\n╔════════════════════════════════════════════════╗")
  (princ "\n║   WiFi Heat Map Generator - مولد خريطة الحرارة  ║")
  (princ "\n╚════════════════════════════════════════════════╝\n")
  
  ;; Load DCL Dialog
  (setq dcl-id (WHM:LOAD-DCL))
  
  (if (< dcl-id 0)
    (progn
      (princ "\n✗ فشل تحميل Dialog Box - Cancelled")
      (exit)
    )
  )
  
  ;; Show Main Dialog
  (if (new_dialog "wifi_heatmap_dialog" dcl-id)
    (progn
      ;; Set default values
      (set_tile "freq_24" "1")
      (set_tile "wall_concrete" "1")
      (set_tile "wifi_count" "1")
      (set_tile "grid_size" "0.5")
      
      ;; Button Actions
      (action_tile "ok" "(done_dialog 1)")
      (action_tile "cancel" "(done_dialog 0)")
      (action_tile "help_wifi" "(WHM:HELP-WIFI)")
      
      ;; Show dialog
      (if (= (start_dialog) 1)
        (progn
          ;; Get selected values
          (setq freq-choice (WHM:GET-FREQUENCY-FROM-DIALOG))
          (setq wall-choice (WHM:GET-WALL-TYPE-FROM-DIALOG))
          (setq wifi-count (atoi (get_tile "wifi_count")))
          
          ;; Validate wifi count
          (if (or (< wifi-count 1) (> wifi-count 10))
            (setq wifi-count 1)
          )
          
          ;; Get boundary from user
          (princ "\n\n┌─────────────────────────────────────────────┐")
          (princ "\n│  رجاءً حدد الفراغ (خط، بولاين، أو مستطيل)     │")
          (princ "\n│  Select boundary (Line, Polyline, Rectangle)│")
          (princ "\n└─────────────────────────────────────────────┘\n")
          
          (setq boundary (WHM:GET-BOUNDARY))
          
          (if (null boundary)
            (progn (princ "\n✗ تم الإلغاء - Cancelled") (exit))
          )
          
          ;; Get WiFi Access Points
          (setq ap-list (WHM:GET-ACCESS-POINTS wifi-count boundary))
          
          ;; Process
          (WHM:MAIN-PROCESS freq-choice wall-choice ap-list boundary)
          
          ;; Show Results Dialog
          (WHM:SHOW-RESULTS-DIALOG dcl-id)
          
          (princ "\n✓ تم الانتهاء بنجاح - Process Completed!")
        )
        (princ "\n✗ تم الإلغاء - Cancelled")
      )
      
      (unload_dialog dcl-id)
    )
    (progn
      (princ "\n✗ فشل فتح Dialog Box")
      (unload_dialog dcl-id)
    )
  )
  
  (princ)
)

;; ============================================================================
;; Dialog Helper Functions
;; ============================================================================

(defun WHM:GET-FREQUENCY-FROM-DIALOG ()
  (if (= (get_tile "freq_24") "1")
    (list "2.4 GHz" 2400)
    (list "5 GHz" 5000)
  )
)

(defun WHM:GET-WALL-TYPE-FROM-DIALOG ()
  (cond
    ((= (get_tile "wall_concrete") "1") (list "خرسانة" 15))
    ((= (get_tile "wall_brick") "1") (list "طوب" 8))
    ((= (get_tile "wall_drywall") "1") (list "جبس" 3))
    ((= (get_tile "wall_metal") "1") (list "معادن" 25))
    ((= (get_tile "wall_glass") "1") (list "زجاج" 2))
    (t (list "خرسانة" 15))
  )
)

(defun WHM:HELP-WIFI ()
  (alert "أدخل عدد من 1 إلى 10 أجهزة واي فاي\nEnter number from 1 to 10 WiFi devices")
)

(defun WHM:SHOW-RESULTS-DIALOG (dcl-id)
  (if (new_dialog "results_dialog" dcl-id)
    (progn
      (action_tile "ok" "(done_dialog 1)")
      (start_dialog)
    )
  )
)

;; ============================================================================
;; Boundary Detection - FIXED
;; ============================================================================

(defun WHM:GET-BOUNDARY (/ ent obj obj-type verts)
  (setq ent (car (nentsel "\nاختر الكائن / Select object: ")))
  
  (if (null ent)
    (progn
      (princ "\n✗ لم يتم اختيار كائن")
      (exit)
    )
  )
  
  (setq obj (vlax-ename->vla-object ent))
  
  (if (null obj)
    (progn
      (princ "\n✗ خطأ: الكائن غير صحيح")
      (exit)
    )
  )
  
  (setq obj-type (vlax-get obj 'ObjectName))
  
  (princ (strcat "\n✓ تم اختيار: " obj-type))
  
  (cond
    ;; LINE
    ((= obj-type "AcDbLine")
     (progn
       (princ "\n✓ تم تحديد Line")
       (list
         (vlax-get (vlax-get obj 'StartPoint) 'Coordinates)
         (vlax-get (vlax-get obj 'EndPoint) 'Coordinates)
       )
     )
    )
    ;; LWPOLYLINE (Closed)
    ((= obj-type "AcDbLWPolyline")
     (progn
       (princ "\n✓ تم تحديد Polyline")
       (setq verts (list))
       (setq i 0)
       (while (< i (vlax-get obj 'NumberOfVertices))
         (setq pt (vlax-invoke obj 'GetBulge i))
         (setq verts (append verts (list (vlax-get (vlax-invoke obj 'GetPoint i) 'Coordinates))))
         (setq i (1+ i))
       )
       verts
     )
    )
    ;; 3D POLYLINE
    ((= obj-type "AcDb3dPolyline")
     (progn
       (princ "\n✓ تم تحديد 3D Polyline")
       (WHM:EXTRACT-3DPOLYLINE-VERTS ent)
     )
    )
    ;; LWPOLYLINE 2D
    ((= obj-type "AcDb2dPolyline")
     (progn
       (princ "\n✓ تم تحديد 2D Polyline")
       (WHM:EXTRACT-POLYLINE-VERTS ent)
     )
    )
    ;; RECTANGLE / CIRCLE
    ((= obj-type "AcDbCircle")
     (progn
       (princ "\n✓ تم تحديد Circle")
       (WHM:CIRCLE-TO-BOUNDARY obj)
     )
    )
    (t
     (progn
       (princ "\n✗ نوع الكائن غير مدعوم")
       (exit)
     )
    )
  )
)

(defun WHM:EXTRACT-POLYLINE-VERTS (pline-ent / obj count i verts)
  (setq obj (vlax-ename->vla-object pline-ent))
  (setq count (vlax-get obj 'NumberOfVertices))
  (setq verts (list))
  
  (setq i 0)
  (while (< i count)
    (setq pt (vlax-invoke obj 'GetPoint i))
    (if pt
      (setq verts (append verts (list (vlax-get pt 'Coordinates))))
    )
    (setq i (1+ i))
  )
  verts
)

(defun WHM:EXTRACT-3DPOLYLINE-VERTS (pline-ent / obj count i verts)
  (setq obj (vlax-ename->vla-object pline-ent))
  (setq count (vlax-get obj 'NumberOfVertices))
  (setq verts (list))
  
  (setq i 0)
  (while (< i count)
    (setq pt (vlax-invoke obj 'GetPoint i))
    (if pt
      (setq verts (append verts (list (vlax-get pt 'Coordinates))))
    )
    (setq i (1+ i))
  )
  verts
)

(defun WHM:CIRCLE-TO-BOUNDARY (circle-obj / center radius)
  (setq center (vlax-get circle-obj 'Center))
  (setq radius (vlax-get circle-obj 'Radius))
  
  (list
    (list (- (car (vlax-get center 'Coordinates)) radius) (cadr (vlax-get center 'Coordinates)) 0)
    (list (+ (car (vlax-get center 'Coordinates)) radius) (cadr (vlax-get center 'Coordinates)) 0)
  )
)

;; ============================================================================
;; Get Access Point Locations
;; ============================================================================

(defun WHM:GET-ACCESS-POINTS (count boundary / ap-list i pt)
  (setq ap-list (list))
  (setq i 1)
  
  (while (<= i count)
    (princ (strcat "\n► حدد موقع جهاز الواي فاي رقم " (itoa i)))
    (princ (strcat "\n  Select WiFi AP location #" (itoa i) " في الرسمة: "))
    
    (setq pt (getpoint))
    (if (not (null pt))
      (progn
        (setq ap-list (append ap-list (list pt)))
        (princ "\n✓ تم تحديد الموقع")
      )
      (progn
        (princ "\n✗ لم يتم تحديد نقطة - تحديد مرة أخرى")
        (setq i (- i 1))
      )
    )
    (setq i (1+ i))
  )
  ap-list
)

;; ============================================================================
;; Main Processing
;; ============================================================================

(defun WHM:MAIN-PROCESS (freq wall ap-list boundary / grid-points)
  (princ "\n\n🔄 جاري المعالجة...")
  
  ;; Generate Grid and Calculate Signal Strength
  (setq grid-points (WHM:GENERATE-GRID boundary ap-list freq wall))
  
  (princ (strcat "\n✓ تم إنشاء " (itoa (length grid-points)) " نقطة في الشبكة"))
  
  ;; Create Heat Map Visualization
  (WHM:CREATE-HEATMAP grid-points)
  
  ;; Create Legend
  (WHM:CREATE-LEGEND boundary freq wall)
)

;; ============================================================================
;; Grid Generation & Signal Calculation
;; ============================================================================

(defun WHM:GENERATE-GRID (boundary ap-list freq wall / grid-size bounds min-pt max-pt grid-points x y pt signal)
  (setq grid-size 0.5)  ;; 0.5m × 0.5m grid
  (setq bounds (WHM:GET-BOUNDARY-BOUNDS boundary))
  (setq min-pt (car bounds))
  (setq max-pt (cadr bounds))
  (setq grid-points (list))
  
  (princ "\n🔍 جاري حساب قوة الإشارة...")
  
  ;; Generate grid points and calculate signal strength
  (setq x (car min-pt))
  (while (<= x (car max-pt))
    (setq y (cadr min-pt))
    (while (<= y (cadr max-pt))
      (setq pt (list x y 0))
      
      ;; Check if point is inside boundary
      (if (WHM:POINT-IN-POLYGON pt boundary)
        (setq grid-points (append grid-points
          (list
            (list pt (WHM:CALCULATE-SIGNAL pt ap-list freq wall))
          )
        ))
      )
      (setq y (+ y grid-size))
    )
    (setq x (+ x grid-size))
  )
  
  grid-points
)

(defun WHM:GET-BOUNDARY-BOUNDS (boundary / min-x max-x min-y max-y pt)
  (setq min-x 999999 max-x -999999 min-y 999999 max-y -999999)
  
  (foreach pt boundary
    (setq min-x (min min-x (car pt)))
    (setq max-x (max max-x (car pt)))
    (setq min-y (min min-y (cadr pt)))
    (setq max-y (max max-y (cadr pt)))
  )
  
  (list (list min-x min-y 0) (list max-x max-y 0))
)

(defun WHM:POINT-IN-POLYGON (pt polygon / count i x y x1 y1 x2 y2 inside)
  ;; Ray casting algorithm
  (setq x (car pt) y (cadr pt) count (length polygon) inside nil)
  (setq i 0)
  
  (if (< count 2)
    (setq inside t)
    (progn
      (while (< i count)
        (setq x1 (car (nth i polygon)))
        (setq y1 (cadr (nth i polygon)))
        (setq x2 (car (nth (rem (1+ i) count) polygon)))
        (setq y2 (cadr (nth (rem (1+ i) count) polygon)))
        
        (if (and
          (or (and (< y1 y) (>= y2 y)) (and (< y2 y) (>= y1 y)))
          (< x (+ x1 (/ (* (- x2 x1) (- y y1)) (- y2 y1))))
        )
          (setq inside (not inside))
        )
        (setq i (1+ i))
      )
    )
  )
  inside
)

(defun WHM:CALCULATE-SIGNAL (pt ap-list freq wall / signal total-signal count dist attenuation tx-power)
  ;; Free Space Path Loss + Wall Attenuation
  ;; Formula: RSSI = TX_POWER - (20*log10(distance) + 20*log10(frequency) + WALL_LOSS - 27.55)
  
  (setq tx-power 20)  ;; TX Power in dBm (typical WiFi router)
  (setq total-signal 0 count 0)
  
  (foreach ap ap-list
    (setq dist (WHM:DISTANCE pt ap))
    (if (> dist 0.1)  ;; Avoid division by zero
      (progn
        ;; Free space path loss (simplified)
        (setq attenuation (+ 
          (* 20 (log (/ dist 1)))  ;; distance component
          (* 20 (log (/ (car (cdr freq)) 1000)))  ;; frequency component
          (cadr wall)  ;; wall attenuation
          -27.55  ;; constant
        ))
        (setq signal (- tx-power attenuation))  ;; RSSI = TX - Loss
        (setq total-signal (+ total-signal signal))
        (setq count (1+ count))
      )
    )
  )
  
  (if (> count 0)
    (/ total-signal count)
    -100
  )
)

(defun WHM:DISTANCE (pt1 pt2)
  (sqrt
    (+
      (* (- (car pt1) (car pt2)) (- (car pt1) (car pt2)))
      (* (- (cadr pt1) (cadr pt2)) (- (cadr pt1) (cadr pt2)))
    )
  )
)

;; ============================================================================
;; Heat Map Visualization
;; ============================================================================

(defun WHM:CREATE-HEATMAP (grid-points / pt-data signal color-code)
  (princ "\n📊 جاري رسم خريطة الحرارة...")
  
  (foreach point-data grid-points
    (setq pt (car point-data))
    (setq signal (cadr point-data))
    (setq color-code (WHM:GET-COLOR-CODE signal))
    
    ;; Draw small circle with corresponding color
    (command "CIRCLE" pt 0.15)
    (command "CHANGE" "LAST" "" "C" color-code "")
  )
  
  (princ "\n✓ تم رسم خريطة الحرارة بنجاح")
)

(defun WHM:GET-COLOR-CODE (signal / color)
  (cond
    ((>= signal -30) 3)   ;; Green - Excellent
    ((>= signal -60) 2)   ;; Yellow - Good
    ((>= signal -80) 50)  ;; Orange - Fair
    (t 1)                  ;; Red - Poor
  )
)

;; ============================================================================
;; Legend Creation
;; ============================================================================

(defun WHM:CREATE-LEGEND (boundary freq wall / legend-origin text-height freq-name wall-name)
  (princ "\n📋 جاري إنشاء الرسم التوضيحي...")
  
  ;; Get boundary bounds to place legend
  (setq bounds (WHM:GET-BOUNDARY-BOUNDS boundary))
  (setq max-pt (cadr bounds))
  (setq legend-origin (list (+ (car max-pt) 2) (cadr max-pt) 0))
  (setq text-height 0.4)
  
  ;; Get names
  (setq freq-name (car freq))
  (setq wall-name (car wall))
  
  ;; Title
  (command "TEXT" legend-origin text-height 0 "━━━━━ Legend ━━━━━")
  
  ;; Frequency and Wall Info
  (command "TEXT" 
    (list (car legend-origin) (- (cadr legend-origin) 0.7) 0)
    text-height 0
    (strcat "التردد / Freq: " freq-name)
  )
  
  (command "TEXT"
    (list (car legend-origin) (- (cadr legend-origin) 1.3) 0)
    text-height 0
    (strcat "الحائط / Wall: " wall-name)
  )
  
  ;; Color entries
  (command "TEXT" 
    (list (car legend-origin) (- (cadr legend-origin) 2.1) 0)
    text-height 0
    "🟢 >= -30 dBm ممتاز"
  )
  
  (command "TEXT"
    (list (car legend-origin) (- (cadr legend-origin) 2.7) 0)
    text-height 0
    "🟡 -30 إلى -60 جيد"
  )
  
  (command "TEXT"
    (list (car legend-origin) (- (cadr legend-origin) 3.3) 0)
    text-height 0
    "🟠 -60 إلى -80 متوسط"
  )
  
  (command "TEXT"
    (list (car legend-origin) (- (cadr legend-origin) 3.9) 0)
    text-height 0
    "🔴 < -80 dBm ضعيف"
  )
  
  (princ "\n✓ تم إنشاء الرسم التوضيحي بنجاح")
)

;; ============================================================================
;; Load Message
;; ============================================================================

(princ "\n╔════════════════════════════════════════════════╗")
(princ "\n║  WiFi Heat Map Generator v2.1 - تم التحميل      ║")
(princ "\n║  اكتب: WHM للبدء                             ║")
(princ "\n║  Type: WHM to start                          ║")
(princ "\n║  ملاحظة: تأكد من وجود ملف wifi-heatmap.dcl     ║")
(princ "\n║  Note: Ensure wifi-heatmap.dcl exists         ║")
(princ "\n╚════════════════════════════════════════════════╝")
(princ)
