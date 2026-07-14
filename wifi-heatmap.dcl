// ============================================================================
// WiFi Heat Map Generator - Dialog Definition Language
// نظام توزيع خريطة الحرارة للواي فاي
// ============================================================================

wifi_heatmap_dialog : dialog {
  label = "WiFi Heat Map Generator - مولد خريطة الحرارة";
  
  // ─────────────────────────────────────────────────────────────
  // FREQUENCY SELECTION
  // ─────────────────────────────────────────────────────────────
  boxed_column {
    label = "اختر التردد / Select Frequency";
    radio_button {
      key = "freq_24";
      label = "2.4 GHz";
      value = 1;
    }
    radio_button {
      key = "freq_5";
      label = "5 GHz";
    }
  }
  
  // ─────────────────────────────────────────────────────────────
  // WALL TYPE SELECTION
  // ─────────────────────────────────────────────────────────────
  boxed_column {
    label = "نوع الحائط / Wall Type";
    radio_button {
      key = "wall_concrete";
      label = "خرسانة / Concrete";
      value = 1;
    }
    radio_button {
      key = "wall_brick";
      label = "طوب / Brick";
    }
    radio_button {
      key = "wall_drywall";
      label = "جبس / Drywall";
    }
    radio_button {
      key = "wall_metal";
      label = "معادن / Metal";
    }
    radio_button {
      key = "wall_glass";
      label = "زجاج / Glass";
    }
  }
  
  // ─────────────────────────────────────────────────────────────
  // WIFI ACCESS POINTS COUNT
  // ─────────────────────────────────────────────────────────────
  boxed_column {
    label = "عدد أجهزة الواي فاي / WiFi Access Points";
    
    row {
      label = "العدد:";
      edit_box {
        key = "wifi_count";
        label = "";
        value = "1";
        edit_width = 10;
      }
      button {
        key = "help_wifi";
        label = "?";
        width = 2;
        fixed_width = true;
      }
    }
  }
  
  // ─────────────────────────────────────────────────────────────
  // GRID SIZE
  // ─────────────────────────────────────────────────────────────
  boxed_column {
    label = "حجم Grid / Grid Size";
    
    row {
      label = "الحجم (متر):";
      edit_box {
        key = "grid_size";
        label = "";
        value = "0.5";
        edit_width = 10;
      }
    }
  }
  
  // ─────────────────────────────────────────────────────────────
  // BUTTONS
  // ─────────────────────────────────────────────────────────────
  row {
    alignment = centered;
    
    button {
      key = "ok";
      label = "تابع / Continue";
      width = 15;
      is_default = true;
    }
    
    button {
      key = "cancel";
      label = "إلغاء / Cancel";
      width = 15;
      is_cancel = true;
    }
  }
  
  // ─────────────────────────────────────────────────────────────
  // INFO TEXT
  // ─────────────────────────────────────────────────────────────
  text {
    label = "ملاحظة: اختر نوع التردد ونوع الحائط، ثم سيطلب منك تحديد الفراغ والواي فاي";
  }
}

// ============================================================================
// INFORMATION DIALOG
// ============================================================================

info_dialog : dialog {
  label = "معلومات / Information";
  
  text {
    label = "عدد أجهزة الواي فاي:";
  }
  text {
    label = "أدخل عدد من 1 إلى 10 أجهزة";
  }
  text {
    label = "أو اترك القيمة الافتراضية (1)";
  }
  
  row {
    alignment = centered;
    button {
      key = "ok";
      label = "حسناً / OK";
      is_default = true;
    }
  }
}

// ============================================================================
// BOUNDARY SELECTION DIALOG
// ============================================================================

boundary_dialog : dialog {
  label = "تحديد الفراغ / Select Boundary";
  
  text {
    label = "┌─────────────────────────────────────┐";
  }
  text {
    label = "│ اختر الكائن من الرسمة:              │";
  }
  text {
    label = "│ - خط (Line)                       │";
  }
  text {
    label = "│ - بولاين مقفولة (Closed Polyline)│";
  }
  text {
    label = "│ - مستطيل (Rectangle)              │";
  }
  text {
    label = "└─────────────────────────────────────┘";
  }
  
  row {
    alignment = centered;
    button {
      key = "ok";
      label = "تم الاختيار / Done";
      is_default = true;
    }
  }
}

// ============================================================================
// ACCESS POINT SELECTION DIALOG
// ============================================================================

ap_selection_dialog : dialog {
  label = "تحديد أجهزة الواي فاي / Select Access Points";
  
  text {
    label = "حدد موقع كل جهاز واي فاي في الرسمة";
  }
  text {
    label = "اضغط على موقع الجهاز ثم انقر OK";
  }
  
  row {
    alignment = centered;
    button {
      key = "select";
      label = "اختر الموقع / Select Location";
      width = 20;
      is_default = true;
    }
    button {
      key = "cancel";
      label = "إلغاء / Cancel";
      width = 15;
    }
  }
  
  text {
    key = "ap_count";
    label = "عدد الأجهزة المتبقية: 1";
  }
}

// ============================================================================
// RESULTS DIALOG
// ============================================================================

results_dialog : dialog {
  label = "النتائج / Results";
  
  text {
    label = "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━";
  }
  
  text {
    label = "تم إنشاء خريطة الحرارة بنجاح!";
  }
  
  text {
    label = "";
  }
  
  boxed_column {
    label = "شرح الألوان / Color Legend";
    
    text {
      label = "🟢 أخضر: إشارة ممتازة (>= -30 dBm)";
    }
    text {
      label = "🟡 أصفر: إشارة جيدة (-30 إلى -60 dBm)";
    }
    text {
      label = "🟠 برتقالي: إشارة متوسطة (-60 إلى -80 dBm)";
    }
    text {
      label = "🔴 أحمر: إشارة ضعيفة (< -80 dBm)";
    }
  }
  
  row {
    alignment = centered;
    button {
      key = "ok";
      label = "حسناً / OK";
      is_default = true;
    }
  }
}
