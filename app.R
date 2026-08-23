options(repos = c(
  openvolley = "https://openvolley.r-universe.dev",
  CRAN = "https://cran.rstudio.com/"
))

library(shiny)
library(datavolley)
library(dplyr)
library(shinyjs)

ui <- fluidPage(
  useShinyjs(),
  tags$head(
    tags$style(HTML("
      /* Page Setup for Screen & Print */
      body { background-color: #f2f2f2; font-family: 'Arial', sans-serif; margin: 0; padding: 0; }
      
      /* Top Control Bar (Fixed for Screen) */
      .top-control-bar {
        background: #ffffff;
        border-bottom: 2px solid #000;
        padding: 10px 20px;
        margin-bottom: 20px;
        box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        display: flex;
        align-items: center;
        gap: 20px;
      }
      .top-control-bar .form-group { margin-bottom: 0 !important; width: 100%; }
      .top-control-bar label { font-size: 11px; font-weight: 800; text-transform: uppercase; }

      /* Report Layout (Full Width Centered) */
      .main-container {
        display: flex;
        flex-direction: column;
        align-items: center;
        padding-bottom: 40px;
      }

      .report-page { 
        width: 210mm; 
        min-height: 297mm; 
        background: white; 
        padding: 15mm; 
        box-sizing: border-box;
        border: 2px solid #000; 
        box-shadow: 4px 4px 0px #ccc; 
        margin-bottom: 20px;
        position: relative;
      }

      .header-bar { display: flex; width: 100%; margin-bottom: 12px; height: 40px; border: 1px solid #000; }
      .h-name-head { width: 25%; background: #000; color: white; display: flex; align-items: center; justify-content: center; font-size: 11px; font-weight: 900; text-transform: uppercase; text-align: center; padding: 0 5px; }
      .vs-label-head { width: 50%; display: flex; align-items: center; justify-content: center; font-size: 14px; font-weight: 900; color: #000; text-transform: uppercase; letter-spacing: 2px; }
      .a-name-head { width: 25%; background: #d92121; color: white; display: flex; align-items: center; justify-content: center; font-size: 11px; font-weight: 900; text-transform: uppercase; text-align: center; padding: 0 5px; }

      .stat-row { display: flex; height: 30px; margin-bottom: 2px; color: white; font-weight: bold; border: 1px solid #000; }
      .h-val { background-color: #000; width: 15%; display: flex; align-items: center; justify-content: center; font-size: 14px; }
      .s-lab { background-color: #1a1a1a; width: 70%; display: flex; align-items: center; justify-content: center; border-left: 1px dashed #fff; border-right: 1px dashed #fff; text-transform: uppercase; font-size: 9px; text-align: center; }
      .s-lab-error { color: #d92121 !important; font-weight: 900; }
      .a-val { background-color: #d92121; width: 15%; display: flex; align-items: center; justify-content: center; font-size: 14px; }
      
      .total-pts-row { display: flex; height: 34px; margin-bottom: 5px; color: #000; font-weight: 900; border: 2px solid #000; background-color: #FFB800; }
      .total-pts-row .h-val, .total-pts-row .a-val, .total-pts-row .s-lab { background-color: transparent; color: #000; border: none; font-size: 16px; }
      .total-pts-row .s-lab { font-size: 11px; border-left: 1px solid #000; border-right: 1px solid #000; }

      .perc-title { font-weight: bold; margin-top: 8px; font-size: 10px; text-transform: uppercase; color: #333; }
      .bar-frame { display: flex; height: 20px; background: #ddd; margin-bottom: 5px; position: relative; border: 1px solid #999; }
      .bar-h { background: #000; height: 100%; color: white; display: flex; align-items: center; padding-left: 6px; font-size: 11px; font-weight: 900; }
      .bar-a { background: #d92121; height: 100%; color: white; display: flex; align-items: center; justify-content: flex-end; padding-right: 6px; margin-left: auto; font-size: 11px; font-weight: 900; }
      
      .team-header-h { background: #000; color: white; padding: 4px; margin-top: 12px; font-weight: 900; font-size: 9px; text-transform: uppercase; text-align: center; }
      .team-header-a { background: #d92121; color: white; padding: 4px; margin-top: 12px; font-weight: 900; font-size: 9px; text-transform: uppercase; text-align: center; }
      .cat-head { font-size: 8px; font-weight: 800; color: #444; margin-top: 6px; border-bottom: 1px solid #ccc; text-transform: uppercase; padding-bottom: 1px; }
      .leader-table { width: 100%; font-size: 9px; border-collapse: collapse; table-layout: fixed; margin-bottom: 8px; }
      .leader-table td { padding: 3px 2px; border-bottom: 1px solid #eee; overflow: hidden; white-space: nowrap; }
      .p-name-cell { width: 60%; font-weight: bold; text-align: left; border-right: 1px solid #f0f0f0; }
      .p-val-cell { width: 40%; font-weight: 900; text-align: right; color: #333; padding-right: 3px; }

      /* --- BOX SCORE TABLE STYLES --- */
      .vnl-table { width: 100%; font-size: 11px; border-collapse: collapse; margin-top: 6px; border-bottom: 1.5px solid #000; }
      .vnl-table th { background: #f0f0f0; color: #000; padding: 5px 3px; text-align: center; text-transform: uppercase; border-top: 1.5px solid #000; border-bottom: 1px solid #000; font-weight: 900; font-size: 10px; }
      .vnl-table td { padding: 5px 3px; text-align: center; border-bottom: 1px solid #eee; font-weight: bold; }
      .vnl-header-group { background: #1a1a1a !important; color: #fff !important; font-size: 9.5px; }
      .vnl-player-name { text-align: left !important; padding-left: 6px !important; width: 130px; }
      .vnl-total-col { background-color: #f9f9f9; border-left: 1px solid #ddd; border-right: 1px solid #ddd; font-size: 11px; font-weight: 900; }

      .exp-table { width: 100%; font-size: 8.5px; border-collapse: collapse; margin-top: 6px; border: 1px solid #000; }
      .exp-table th { background: #1a1a1a; color: white; padding: 5px 3px; text-align: center; text-transform: uppercase; border: 1px solid #000; font-size: 8px; }
      .exp-table td { padding: 5px 3px; text-align: center; border: 1px solid #ddd; font-weight: bold; font-size: 9px; }
      .exp-label-col { background: #f0f0f0; font-weight: 900; text-align: left !important; padding-left: 6px !important; width: 42%; font-size: 9px !important; }
      .sub-header-row { background: #e0e0e0; font-weight: 900; text-align: center; text-transform: uppercase; font-size: 8.5px; }

      .eff-type-table { width: 100%; font-size: 9px; border-collapse: collapse; margin-top: 10px; border: 1px solid #000; }
      .eff-type-table th { background: #f0f0f0; padding: 5px; border: 1px solid #000; text-transform: uppercase; font-weight: 900; text-align: center; }
      .eff-type-table td { padding: 5px; border: 1px solid #eee; text-align: center; font-weight: bold; }
      .eff-type-label { text-align: left !important; background: #fcfcfc; width: 42%; border-right: 1px solid #eee; font-weight: 900 !important; }

      /* --- ROTATION SUMMARY TABLE STYLES --- */
      .rotation-table { width: 100%; font-size: 9px; border-collapse: collapse; margin-top: 6px; border: 1px solid #000; }
      .rotation-table th { background: #1a1a1a; color: white; padding: 5px 3px; text-align: center; text-transform: uppercase; border: 1px solid #000; font-size: 8px; }
      .rotation-table td { padding: 5px 3px; text-align: center; border: 1px solid #eee; font-weight: bold; font-size: 9px; }
      .rotation-table .rot-label-col { background: #f0f0f0; font-weight: 900; text-align: left !important; padding-left: 6px !important; width: 50px; white-space: nowrap; }
      .rotation-table .rot-team-row { background-color: #e2e8f0 !important; color: #000 !important; font-weight: 900 !important; }

      /* --- SET-BY-SET BREAKDOWN TABLE STYLES --- */
      .setbreak-table { width: 100%; font-size: 10px; border-collapse: collapse; margin-top: 10px; border: 1px solid #000; }
      .setbreak-table th { background: #f0f0f0; padding: 6px 3px; text-align: center; text-transform: uppercase; border: 1px solid #000; font-weight: 900; font-size: 9px; }
      .setbreak-table td { padding: 6px 3px; text-align: center; border: 1px solid #eee; font-weight: bold; }
      .setbreak-team-h { background: #000 !important; color: white !important; font-size: 11px; }
      .setbreak-team-a { background: #d92121 !important; color: white !important; font-size: 11px; }
      .setbreak-center-head { background: #1a1a1a !important; color: white !important; width: 90px; }
      .setbreak-score { background: #fafafa; font-weight: 900; font-size: 13px; border-left: 1px solid #000 !important; border-right: 1px solid #000 !important; }
      .setbreak-win { background-color: #c6f6d5 !important; }
      .setbreak-lose { background-color: #fed7d7 !important; }
      .setbreak-set-label { display: block; font-size: 8px; font-weight: 800; color: #555; text-transform: uppercase; margin-top: 2px; }
      .setbreak-total-row { background-color: #fff8dc; font-size: 11px; }
      .setbreak-total-row td { border-top: 2px solid #000; }

      .triangle-wrapper { position: relative; width: 320px; height: 280px; margin: 40px auto; }
      .triangle-shape { width: 0; height: 0; border-left: 160px solid transparent; border-right: 160px solid transparent; border-bottom: 240px solid #5B9BD5; position: absolute; top: 0; left: 0; }
      .triangle-text { position: absolute; width: 140px; left: 50%; transform: translateX(-50%); text-align: center; top: 110px; color: white; font-weight: 900; text-shadow: 1px 1px 2px #000; line-height: 1; word-wrap: break-word; }
      .vs-small { font-size: 11px; text-decoration: underline; margin: 2px 0; display: block; }
      
      .label-box { position: absolute; background: white; border: 1px solid #000; padding: 3px 8px; font-size: 13px; font-weight: 900; white-space: nowrap; }
      .top-label { top: -35px; left: 50%; transform: translateX(-50%); }
      .left-label { bottom: -10px; left: -80px; }
      .right-label { bottom: -10px; right: -80px; }
      
      .winner-footnote { text-align: center; font-size: 10px; font-style: italic; color: #d92121; font-weight: 900; margin-top: -20px; margin-bottom: 20px; }
      .diag-box { margin-top: 10px; padding: 8px; border-left: 4px solid #000; background: #f9f9f9; font-size: 9px; line-height: 1.4; }

      /* Exact A4 Print Styling */
      @media print {
        @page {
          size: A4 portrait;
          margin: 0;
        }
        body {
          background: white !important;
        }
        .no-print { 
          display: none !important; 
        }
        .main-container {
          padding: 0 !important;
          margin: 0 !important;
          display: block !important;
        }
        .report-page { 
          width: 210mm !important;
          height: 297mm !important;
          max-height: 297mm !important;
          margin: 0 !important;
          padding: 12mm 15mm !important;
          border: none !important;
          box-shadow: none !important;
          page-break-after: always !important;
          page-break-inside: avoid !important;
          box-sizing: border-box !important;
        }
        * { 
          -webkit-print-color-adjust: exact !important; 
          print-color-adjust: exact !important; 
        }
      }
    "))
  ),
  
  # Horizontal Control Header
  div(class = "top-control-bar no-print",
      div(style="width: 35%;", fileInput("file", "Upload .DVW File", width = "100%")),
      div(style="width: 35%;", uiOutput("set_picker")),
      div(style="width: 30%; text-align: right;", 
          actionButton("print_btn", "Export to PDF (A4)", class = "btn-primary", style="font-weight: bold; margin-top: 24px; height: 38px;"))
  ),
  
  # Main Content View Area
  div(class = "main-container",
      uiOutput("full_report")
  )
)

server <- function(input, output) {
  dv_data <- reactive({ req(input$file); dv_read(input$file$datapath) })
  
  observeEvent(input$print_btn, { runjs("window.print();") })
  
  output$set_picker <- renderUI({ 
    req(dv_data())
    selectInput("set_sel", "Set Filter:", choices = c("Full Match" = 0, unique(dv_data()$plays$set_number)), width = "100%") 
  })
  
  # Small shared formatting helpers
  fmt_eff <- function(x) sprintf("%.3f", round(x, 3))
  fmt_pct <- function(x) paste0(round(x), "%")
  
  get_reception_kill_data <- function(px, tm) {
    rec_all <- px %>% filter(team == tm, skill == "Reception")
    tot_rec <- nrow(rec_all)
    
    calc_kill_stats <- function(codes) {
      grp_rec <- rec_all %>% filter(evaluation_code %in% codes)
      n_grp <- nrow(grp_rec)
      if(n_grp == 0) return(list(dist = "0%", kill_pct = "0%", eff = "0.000"))
      
      fb_attacks <- px %>% 
        filter(team == tm, skill == "Attack", phase == "Reception") %>% 
        filter(point_id %in% grp_rec$point_id)
      
      n_atk <- nrow(fb_attacks)
      if(n_atk == 0) return(list(dist = paste0(round((n_grp/tot_rec)*100), "%"), kill_pct = "0%", eff = "0.000"))
      
      kills <- sum(fb_attacks$evaluation == "Winning attack", na.rm = TRUE)
      errors <- sum(fb_attacks$evaluation == "Error" | fb_attacks$evaluation_code == "=", na.rm = TRUE)
      blocked <- sum(fb_attacks$evaluation == "Blocked" | fb_attacks$evaluation_code == "/", na.rm = TRUE)
      list(
        dist = paste0(round((n_grp/tot_rec)*100), "%"), 
        kill_pct = paste0(round((kills / n_atk) * 100), "%"),
        eff = fmt_eff((kills - errors - blocked) / n_atk)
      )
    }
    
    fb_all <- px %>% filter(team == tm, skill == "Attack", phase == "Reception")
    if(nrow(fb_all) > 0) {
      fb_kills <- sum(fb_all$evaluation == "Winning attack", na.rm = TRUE)
      fb_errors <- sum(fb_all$evaluation == "Error" | fb_all$evaluation_code == "=", na.rm = TRUE)
      fb_blocked <- sum(fb_all$evaluation == "Blocked" | fb_all$evaluation_code == "/", na.rm = TRUE)
      overall_fb_kill <- paste0(round((fb_kills / nrow(fb_all)) * 100), "%")
      overall_fb_eff <- fmt_eff((fb_kills - fb_errors - fb_blocked) / nrow(fb_all))
    } else {
      overall_fb_kill <- "0%"
      overall_fb_eff <- "0.000"
    }
    
    list(
      overall_fb = overall_fb_kill,
      overall_fb_eff = overall_fb_eff,
      perf = calc_kill_stats(c("#", "+")), 
      med = calc_kill_stats("!"), 
      poor = calc_kill_stats("-")
    )
  }
  
  get_transition_kill_data <- function(px, tm) {
    tr_all <- px %>% filter(team == tm, skill == "Attack", phase == "Transition")
    overall_tr_kill <- if(nrow(tr_all) > 0) paste0(round((sum(tr_all$evaluation == "Winning attack", na.rm = T) / nrow(tr_all)) * 100), "%") else "0%"
    list(overall_tr = overall_tr_kill)
  }
  
  get_eff_by_category <- function(px, tm) {
    type_map <- list(
      "Outside Hitting" = c("X5","V5","X9"), "Opposite Hitting" = c("X6","V6","X4"),
      "Middle Hitting" = c("X1","X7","CF","CD","CB","XM"), "Backrow Hitting" = c("XP","X8","XR","VP","V8","XB"),
      "Setter Hitting" = c("PP")
    )
    lapply(names(type_map), function(name) {
      atk_plays <- px %>% filter(team == tm, skill == "Attack", attack_code %in% type_map[[name]])
      n_atk <- nrow(atk_plays)
      if(n_atk == 0) return(list(cat = name, val = "-", raw_eff = 0, n = n_atk))
      K <- sum(atk_plays$evaluation == "Winning attack", na.rm = T)
      E <- sum(atk_plays$evaluation %in% c("Error") | atk_plays$evaluation_code == "=", na.rm = T)
      B <- sum(atk_plays$evaluation %in% c("Blocked") | atk_plays$evaluation_code == "/", na.rm = T)
      eff <- sprintf("%.3f", round((K - E - B) / n_atk, 3))
      list(cat = name, val = paste0(eff, " (", n_atk, ")"), raw_eff = eff, n = n_atk)
    })
  }
  
  # ============================================================
  # SET-BY-SET BREAKDOWN
  # ============================================================
  get_set_breakdown <- function(full_px, h_n, a_n) {
    sets <- sort(unique(na.omit(full_px$set_number)))
    rows <- lapply(sets, function(s) {
      sp <- full_px %>% filter(set_number == s)
      h_s <- get_team_stats(h_n, a_n, sp)
      a_s <- get_team_stats(a_n, h_n, sp)
      h_final <- suppressWarnings(max(sp$home_team_score, na.rm = TRUE))
      a_final <- suppressWarnings(max(sp$visiting_team_score, na.rm = TRUE))
      if (!is.finite(h_final)) h_final <- NA
      if (!is.finite(a_final)) a_final <- NA
      list(set = s, h = h_s, a = a_s, h_score = h_final, a_score = a_final)
    })
    list(rows = rows, tot_h = get_team_stats(h_n, a_n, full_px), tot_a = get_team_stats(a_n, h_n, full_px))
  }
  
  render_set_breakdown <- function(sb, h_n, a_n) {
    if (length(sb$rows) == 0) return(HTML("<p style='font-size: 10px;'>No set data available.</p>"))
    
    score_cell <- function(h_score, a_score, label, extra_class = "") {
      h_win <- !is.na(h_score) && !is.na(a_score) && h_score > a_score
      a_win <- !is.na(h_score) && !is.na(a_score) && a_score > h_score
      cls <- paste("setbreak-score", extra_class, if (h_win) "setbreak-win" else if (a_win) "setbreak-lose" else "")
      tags$td(class = cls,
              paste0(ifelse(is.na(h_score), "-", h_score), " - ", ifelse(is.na(a_score), "-", a_score)),
              tags$span(class = "setbreak-set-label", label))
    }
    
    tags$table(class = "setbreak-table",
               tags$thead(
                 tags$tr(tags$th(colspan = 6, h_n, class = "setbreak-team-h"), tags$th("", class = "setbreak-center-head"), tags$th(colspan = 6, a_n, class = "setbreak-team-a")),
                 tags$tr(
                   tags$th("OPP.E"), tags$th("BLK"), tags$th("ACE"), tags$th("KILL"), tags$th("PS%"), tags$th("SO%"),
                   tags$th("SET", class = "setbreak-center-head"),
                   tags$th("PS%"), tags$th("SO%"), tags$th("KILL"), tags$th("ACE"), tags$th("BLK"), tags$th("OPP.E")
                 )
               ),
               tags$tbody(
                 lapply(sb$rows, function(r) {
                   tags$tr(
                     tags$td(r$h$err_a + r$h$err_s), tags$td(r$h$blks), tags$td(r$h$aces), tags$td(r$h$atts),
                     tags$td(fmt_pct(r$h$ps)), tags$td(fmt_pct(r$h$so)),
                     score_cell(r$h_score, r$a_score, paste0("S", r$set)),
                     tags$td(fmt_pct(r$a$ps)), tags$td(fmt_pct(r$a$so)), tags$td(r$a$atts), tags$td(r$a$aces), tags$td(r$a$blks), tags$td(r$a$err_a + r$a$err_s)
                   )
                 }),
                 tags$tr(class = "setbreak-total-row",
                         tags$td(sb$tot_h$err_a + sb$tot_h$err_s), tags$td(sb$tot_h$blks), tags$td(sb$tot_h$aces), tags$td(sb$tot_h$atts),
                         tags$td(fmt_pct(sb$tot_h$ps)), tags$td(fmt_pct(sb$tot_h$so)),
                         score_cell(sb$tot_h$total_pts, sb$tot_a$total_pts, "TOT"),
                         tags$td(fmt_pct(sb$tot_a$ps)), tags$td(fmt_pct(sb$tot_a$so)), tags$td(sb$tot_a$atts), tags$td(sb$tot_a$aces), tags$td(sb$tot_a$blks), tags$td(sb$tot_a$err_a + sb$tot_a$err_s)
                 )
               )
    )
  }
  
  get_phase_points <- function(px, tm, opp) {
    fb <- nrow(px %>% filter(team == tm, skill == "Attack", phase == "Reception", evaluation == "Winning attack")) +
      nrow(px %>% filter(team == opp, skill == "Attack", phase == "Reception", evaluation %in% c("Error") | evaluation_code == "=")) +
      nrow(px %>% filter(team == tm, skill == "Block", phase == "Reception", evaluation == "Winning block"))
    tr <- nrow(px %>% filter(team == tm, skill == "Attack", phase == "Transition", evaluation == "Winning attack")) +
      nrow(px %>% filter(team == opp, skill == "Attack", phase == "Transition", evaluation %in% c("Error") | evaluation_code == "=")) +
      nrow(px %>% filter(team == tm, skill == "Block", phase == "Transition", evaluation == "Winning block"))
    srv <- nrow(px %>% filter(team == tm, skill == "Serve", evaluation == "Ace")) +
      nrow(px %>% filter(team == opp, skill == "Serve", evaluation %in% c("Error") | evaluation_code == "="))
    list(fb = fb, tr = tr, srv = srv)
  }
  
  # ============================================================
  # ROTATION SUMMARY
  # ============================================================
  # datavolley/international scouting tracks the setter's zone (1-6).
  # Convert that to the US "Rotation #" naming convention, keyed off the
  # setter's starting position (P1-P6).
  map_rotation <- function(z) {
    case_when(
      z == 1 ~ "Ro 1", z == 6 ~ "Ro 2", z == 5 ~ "Ro 3",
      z == 4 ~ "Ro 4", z == 3 ~ "Ro 5", z == 2 ~ "Ro 6",
      TRUE ~ NA_character_
    )
  }
  
  get_rotation_summary <- function(px, tm, opp, h_n) {
    # "my_rotation" = the rotation zone of tm's setter at the time of each play.
    # datavolley tracks this continuously via home_setter_position / visiting_setter_position.
    px2 <- px %>% mutate(my_rotation = if (identical(tm, h_n)) home_setter_position else visiting_setter_position)
    
    my_serves   <- px2 %>% filter(skill == "Serve", team == tm)
    opp_serves  <- px2 %>% filter(skill == "Serve", team == opp)
    my_attacks  <- px2 %>% filter(skill == "Attack", team == tm)
    opp_attacks <- px2 %>% filter(skill == "Attack", team == opp)
    my_recept   <- px2 %>% filter(skill == "Reception", team == tm)
    opp_recept  <- px2 %>% filter(skill == "Reception", team == opp)
    
    points_tbl <- px2 %>% filter(!is.na(point_id)) %>% group_by(point_id) %>%
      summarise(Rotation = { v <- na.omit(my_rotation); if (length(v)) v[1] else NA },
                Winner = { w <- na.omit(point_won_by); if (length(w)) w[1] else NA }, .groups = "drop")
    
    eff_fn <- function(d) {
      K <- sum(d$evaluation == "Winning attack", na.rm = TRUE)
      E <- sum(d$evaluation == "Error" | d$evaluation_code == "=", na.rm = TRUE)
      Bk <- sum(d$evaluation == "Blocked" | d$evaluation_code == "/", na.rm = TRUE)
      fmt_eff((K - E - Bk) / pmax(nrow(d), 1))
    }
    pos_fn <- function(d) {
      fmt_pct(sum(d$evaluation_code %in% c("#", "+"), na.rm = TRUE) / pmax(nrow(d), 1) * 100)
    }
    
    by_rot <- function(rot) {
      list(
        `PS%` = { s <- my_serves %>% filter(my_rotation == rot); fmt_pct(sum(s$point_won_by == tm, na.rm = TRUE) / pmax(nrow(s), 1) * 100) },
        `SO%` = { s <- opp_serves %>% filter(my_rotation == rot); fmt_pct(sum(s$point_won_by == tm, na.rm = TRUE) / pmax(nrow(s), 1) * 100) },
        EFF   = eff_fn(my_attacks %>% filter(my_rotation == rot)),
        `o-EFF` = eff_fn(opp_attacks %>% filter(my_rotation == rot)),
        `GP%` = pos_fn(my_recept %>% filter(my_rotation == rot)),
        `o-GP%` = pos_fn(opp_recept %>% filter(my_rotation == rot)),
        `Pts+` = sum(points_tbl$Rotation == rot & points_tbl$Winner == tm, na.rm = TRUE),
        `Pts-` = sum(points_tbl$Rotation == rot & points_tbl$Winner == opp, na.rm = TRUE)
      )
    }
    
    # zone order 1,6,5,4,3,2 maps to Ro 1..Ro 6 respectively, so iterating in
    # this order produces rows already sorted Ro 1 -> Ro 6
    rows <- lapply(c(1, 6, 5, 4, 3, 2), function(r) { v <- by_rot(r); as_tibble(c(ROT = map_rotation(r), v)) })
    rot_tbl <- bind_rows(rows) %>% mutate(`Pts+` = as.numeric(`Pts+`), `Pts-` = as.numeric(`Pts-`)) %>% mutate(`+/-` = `Pts+` - `Pts-`)
    
    team_v <- list(
      `PS%` = fmt_pct(sum(my_serves$point_won_by == tm, na.rm = TRUE) / pmax(nrow(my_serves), 1) * 100),
      `SO%` = fmt_pct(sum(opp_serves$point_won_by == tm, na.rm = TRUE) / pmax(nrow(opp_serves), 1) * 100),
      EFF   = eff_fn(my_attacks), `o-EFF` = eff_fn(opp_attacks),
      `GP%` = pos_fn(my_recept), `o-GP%` = pos_fn(opp_recept),
      `Pts+` = sum(points_tbl$Winner == tm, na.rm = TRUE), `Pts-` = sum(points_tbl$Winner == opp, na.rm = TRUE)
    )
    team_row <- as_tibble(c(ROT = "ALL", team_v)) %>% mutate(`Pts+` = as.numeric(`Pts+`), `Pts-` = as.numeric(`Pts-`)) %>% mutate(`+/-` = `Pts+` - `Pts-`)
    
    bind_rows(rot_tbl, team_row) %>% select(ROT, `PS%`, `SO%`, EFF, `o-EFF`, `GP%`, `o-GP%`, `Pts+`, `Pts-`, `+/-`)
  }
  
  render_rotation_table <- function(rot_tbl) {
    if(is.null(rot_tbl) || nrow(rot_tbl) == 0) return(HTML("<p style='font-size: 10px;'>No rotation data available.</p>"))
    tags$table(class = "rotation-table",
               tags$thead(
                 tags$tr(tags$th("ROT", class="rot-label-col"), tags$th("PS%"), tags$th("SO%"), tags$th("EFF"), tags$th("o-EFF"), tags$th("GP%"), tags$th("o-GP%"), tags$th("Pts+"), tags$th("Pts-"), tags$th("+/-"))
               ),
               tags$tbody(lapply(1:nrow(rot_tbl), function(i) {
                 is_team_row <- rot_tbl$ROT[i] == "ALL"
                 tags$tr(class = if(is_team_row) "rot-team-row" else "",
                         tags$td(if(is_team_row) "TEAM" else rot_tbl$ROT[i], class="rot-label-col"),
                         tags$td(rot_tbl$`PS%`[i]), tags$td(rot_tbl$`SO%`[i]),
                         tags$td(rot_tbl$EFF[i]), tags$td(rot_tbl$`o-EFF`[i]),
                         tags$td(rot_tbl$`GP%`[i]), tags$td(rot_tbl$`o-GP%`[i]),
                         tags$td(rot_tbl$`Pts+`[i]), tags$td(rot_tbl$`Pts-`[i]), tags$td(rot_tbl$`+/-`[i]))
               }))
    )
  }
  
  render_leader_html <- function(px, tm, type) {
    p_tm <- px %>% filter(team == tm)
    if(nrow(p_tm) == 0) return(HTML("-"))
    stats <- if(type == "top") {
      p_tm %>% group_by(Player=player_name) %>% 
        summarize(Pts=sum(evaluation %in% c("Ace","Winning attack","Winning block"), na.rm=T), 
                  K=sum(skill=="Attack" & evaluation=="Winning attack", na.rm=T), 
                  E=sum(skill=="Attack" & (evaluation=="Error" | evaluation_code=="="), na.rm=T), 
                  B=sum(skill=="Attack" & (evaluation=="Blocked" | evaluation_code=="/"), na.rm=T), 
                  Atts=sum(skill=="Attack", na.rm=T), 
                  Eff=if(Atts>0) sprintf("%.3f", round((K-E-B)/Atts, 3)) else "0.000") %>% 
        arrange(desc(Pts)) %>% mutate(Val=paste0(Pts," (",Eff,")")) %>% head(3)
    } else if(type == "blk") {
      p_tm %>% filter(skill == "Block") %>% group_by(Player = player_name) %>% 
        summarize(Blocks = sum(evaluation_code == "#", na.rm = T)) %>% 
        filter(Blocks >= 1) %>% arrange(desc(Blocks)) %>% mutate(Val = as.character(Blocks)) %>% head(3)
    } else if(type == "srv") {
      p_tm %>% filter(skill == "Serve") %>% group_by(Player = player_name) %>%
        summarize(KO = sum(evaluation_code %in% c("#", "+", "/"), na.rm = T), Tot = n(), Pct = if(Tot > 0) round((KO/Tot)*100, 1) else 0) %>%
        filter(Tot >= 2) %>% arrange(desc(Pct)) %>% mutate(Val = paste0(Pct, "%")) %>% head(3)
    } else if(type == "pass") {
      p_tm %>% filter(skill=="Reception") %>% group_by(Player=player_name) %>% 
        summarize(Atts=n(), Pct=if(n()>0) round((sum(evaluation_code %in% c("#","+"))/n())*100, 1) else 0) %>% 
        filter(Atts >= 2) %>% arrange(desc(Pct)) %>% mutate(Val=paste0(Pct,"% (",Atts,")")) %>% head(3)
    }
    if(nrow(stats) == 0) return(HTML("-"))
    rows <- lapply(1:nrow(stats), function(i) tags$tr(tags$td(class="p-name-cell", stats$Player[i]), tags$td(class="p-val-cell", stats$Val[i])))
    tags$table(class="leader-table", tags$tbody(rows))
  }
  
  render_vnl_box_table <- function(stats) {
    if(nrow(stats) == 0) return(HTML("<p style='font-size: 10px;'>No player data available.</p>"))
    tags$table(class="vnl-table",
               tags$thead(
                 tags$tr(tags$th("Player", class="vnl-player-name"), tags$th("Total", class="vnl-total-col"), tags$th("Pts", class="vnl-header-group"), tags$th("Err"), tags$th("Tot"), tags$th("Eff"), tags$th("Pts", class="vnl-header-group"), tags$th("Pts", class="vnl-header-group"), tags$th("Err"), tags$th("Tot"), tags$th("Pos%", class="vnl-header-group")),
                 tags$tr(tags$th(""), tags$th("Points"), tags$th("Atk"), tags$th("E"), tags$th("T"), tags$th("Eff"), tags$th("Blk"), tags$th("Srv"), tags$th("E"), tags$th("T"), tags$th("Rec"))
               ),
               tags$tbody(lapply(1:nrow(stats), function(i) {
                 tags$tr(tags$td(class="vnl-player-name", stats$Player[i]), tags$td(stats$Total[i], class="vnl-total-col"), tags$td(stats$Att_Pts[i]), tags$td(stats$Att_Err[i]), tags$td(stats$Att_Tot[i]), tags$td(stats$Att_Eff[i]), tags$td(stats$Blk_Pts[i]), tags$td(stats$Srv_Pts[i]), tags$td(stats$Srv_Err[i]), tags$td(stats$Srv_Tot[i]), tags$td(if(stats$Rec_Tot[i] > 0) paste0(round((stats$Rec_Pos[i]/stats$Rec_Tot[i])*100),"%") else "-"))
               }))
    )
  }
  
  get_vnl_stats <- function(df, tm) {
    df %>% filter(team == tm, !is.na(player_name)) %>%
      group_by(Player = player_name) %>%
      summarize(
        Att_Pts = sum(skill == "Attack" & evaluation == "Winning attack", na.rm = T), 
        Att_Err = sum(skill == "Attack" & (evaluation == "Error" | evaluation_code == "="), na.rm = T),
        Att_Blk = sum(skill == "Attack" & (evaluation == "Blocked" | evaluation_code == "/"), na.rm = T),
        Att_Tot = sum(skill == "Attack", na.rm = T),
        Att_Eff = if(Att_Tot > 0) sprintf("%.3f", round((Att_Pts - Att_Err - Att_Blk) / Att_Tot, 3)) else "-",
        Blk_Pts = sum(skill == "Block" & evaluation == "Winning block", na.rm = T), 
        Srv_Pts = sum(skill == "Serve" & evaluation == "Ace", na.rm = T), 
        Srv_Err = sum(skill == "Serve" & (evaluation == "Error" | evaluation_code == "="), na.rm = T),
        Srv_Tot = sum(skill == "Serve", na.rm = T), 
        Rec_Pos = sum(skill == "Reception" & evaluation_code %in% c("#","+"), na.rm = T), 
        Rec_Tot = sum(skill == "Reception", na.rm = T),
        Total = Att_Pts + Blk_Pts + Srv_Pts
      ) %>% arrange(desc(Total))
  }
  
  get_team_stats <- function(tm, opp, px) {
    if(is.null(tm) || is.null(opp) || nrow(px) == 0) return(list(aces=0, atts=0, blks=0, err_a=0, err_s=0, so=0, ps=0, pass=0, kill_pct=0, ko_perc=0, total_pts=0))
    p_tm <- px %>% filter(team == tm); p_opp <- px %>% filter(team == opp)
    srv_ko <- sum(p_tm$skill == "Serve" & p_tm$evaluation_code %in% c("#", "+", "/"), na.rm = T)
    srv_tot <- sum(p_tm$skill == "Serve", na.rm = T)
    rec_tot <- sum(p_tm$skill == "Reception", na.rm = T)
    rec_pos <- sum(p_tm$skill == "Reception" & p_tm$evaluation_code %in% c("#", "+"), na.rm = T)
    opp_srv_tot <- nrow(px %>% filter(skill == "Serve" & team == opp))
    tm_so_won <- sum((px %>% filter(skill == "Serve" & team == opp))$point_won_by == tm, na.rm = T)
    tm_srv_tot <- nrow(px %>% filter(skill == "Serve" & team == tm))
    tm_ps_won <- sum((px %>% filter(skill == "Serve" & team == tm))$point_won_by == tm, na.rm = T)
    
    tot_attacks <- sum(p_tm$skill == "Attack", na.rm = T)
    tot_kills <- sum(p_tm$skill == "Attack" & p_tm$evaluation == "Winning attack", na.rm = T)
    kill_pct <- if(tot_attacks > 0) (tot_kills / tot_attacks) * 100 else 0
    
    total_pts <- px %>% 
      filter(point_won_by == tm) %>% 
      summarize(n_points = n_distinct(point_id)) %>% 
      pull(n_points)
    
    list(aces=sum(p_tm$skill == "Serve" & p_tm$evaluation == "Ace", na.rm = T), 
         atts=sum(p_tm$skill == "Attack" & p_tm$evaluation == "Winning attack", na.rm = T),
         blks=sum(p_tm$skill == "Block" & p_tm$evaluation == "Winning block", na.rm = T), 
         err_a=sum(p_opp$skill == "Attack" & (p_opp$evaluation == "Error" | p_opp$evaluation_code == "="), na.rm = T),
         err_s=sum(p_opp$skill == "Serve" & (p_opp$evaluation == "Error" | p_opp$evaluation_code == "="), na.rm = T), 
         so=if(opp_srv_tot > 0) (tm_so_won / opp_srv_tot) * 100 else 0,
         ps=if(tm_srv_tot > 0) (tm_ps_won / tm_srv_tot) * 100 else 0,
         pass=if(rec_tot > 0) (rec_pos / rec_tot) * 100 else 0,
         kill_pct=kill_pct,
         ko_perc=if(srv_tot > 0) (srv_ko / srv_tot) * 100 else 0,
         total_pts = total_pts)
  }
  
  output$full_report <- renderUI({
    req(dv_data()); dv <- dv_data(); px <- dv$plays
    if (!is.null(input$set_sel) && input$set_sel != 0) px <- px %>% filter(set_number == as.numeric(input$set_sel))
    h_n <- dv$meta$teams$team[dv$meta$teams$home_away_team == "*"]; a_n <- dv$meta$teams$team[dv$meta$teams$home_away_team == "a"]
    h_stats <- get_vnl_stats(px, h_n); a_stats <- get_vnl_stats(px, a_n)
    h <- get_team_stats(h_n, a_n, px); a <- get_team_stats(a_n, h_n, px)
    
    h_rec_kill <- get_reception_kill_data(px, h_n); a_rec_kill <- get_reception_kill_data(px, a_n)
    h_tr_kill <- get_transition_kill_data(px, h_n); a_tr_kill <- get_transition_kill_data(px, a_n)
    
    h_eff_cat <- get_eff_by_category(px, h_n); a_eff_cat <- get_eff_by_category(px, a_n)
    
    h_rot <- get_rotation_summary(px, h_n, a_n, h_n); a_rot <- get_rotation_summary(px, a_n, h_n, h_n)
    
    # Set breakdown always reflects the full match, regardless of the Set Filter dropdown
    sb <- get_set_breakdown(dv$plays, h_n, a_n)
    
    set_summaries <- px %>% group_by(set_number) %>% summarize(h_pts = sum(point_won_by == h_n, na.rm=T), a_pts = sum(point_won_by == a_n, na.rm=T)) %>% filter(!is.na(set_number))
    winner_n <- if(sum(set_summaries$h_pts > set_summaries$a_pts, na.rm = T) >= sum(set_summaries$a_pts > set_summaries$h_pts, na.rm = T)) h_n else a_n
    loser_n <- if(winner_n == h_n) a_n else h_n
    w_p <- get_phase_points(px, winner_n, loser_n); l_p <- get_phase_points(px, loser_n, winner_n)
    diff_srv <- w_p$srv - l_p$srv; diff_fb <- w_p$fb - l_p$fb; diff_tr <- w_p$tr - l_p$tr
    fmt_diff <- function(x) if(!is.na(x) && x >= 0) paste0("+", x) else as.character(x)
    
    max_len <- max(nchar(winner_n), nchar(loser_n), na.rm = T)
    font_sz <- if(!is.na(max_len) && max_len > 15) "12px" else if(!is.na(max_len) && max_len > 10) "16px" else "20px"
    
    tagList(
      div(class = "report-page",
          div(class = "header-bar", div(class = "h-name-head", h_n), div(class = "vs-label-head", "MATCH STATS"), div(class = "a-name-head", a_n)),
          lapply(list(
            list(h$aces, "Aces", a$aces), 
            list(h$atts, "Attack Points", a$atts), 
            list(h$blks, "Block Points", a$blks), 
            list(h$err_a, "Opp. Attack Errors", a$err_a), 
            list(h$err_s, "Opp. Service Errors", a$err_s)
          ), function(x) {
            is_error <- x[[2]] %in% c("Opp. Attack Errors", "Opp. Service Errors")
            s_class <- if (is_error) "s-lab s-lab-error" else "s-lab"
            div(class="stat-row", div(class="h-val", x[[1]]), div(class=s_class, x[[2]]), div(class="a-val", x[[3]]))
          }),
          
          div(class="total-pts-row", 
              div(class="h-val", h$total_pts), 
              div(class="s-lab", "Total Won Points"), 
              div(class="a-val", a$total_pts)),
          
          div(class="perc-title", "Sideout %"), div(class="bar-frame", div(class="bar-h", style=paste0("width:", h$so/2, "%;"), paste0(round(h$so),"%")), div(class="bar-a", style=paste0("width:", a$so/2, "%;"), paste0(round(a$so),"%"))),
          div(class="perc-title", "Point Score %"), div(class="bar-frame", div(class="bar-h", style=paste0("width:", h$ps/2, "%;"), paste0(round(h$ps),"%")), div(class="bar-a", style=paste0("width:", a$ps/2, "%;"), paste0(round(a$ps),"%"))),
          div(class="perc-title", "Overall Kill %"), div(class="bar-frame", div(class="bar-h", style=paste0("width:", h$kill_pct/2, "%;"), paste0(round(h$kill_pct),"%")), div(class="bar-a", style=paste0("width:", a$kill_pct/2, "%;"), paste0(round(a$kill_pct),"%"))),
          div(class="perc-title", "Team Passing Pos%"), div(class="bar-frame", div(class="bar-h", style=paste0("width:", h$pass/2, "%;"), paste0(round(h$pass),"%")), div(class="bar-a", style=paste0("width:", a$pass/2, "%;"), paste0(round(a$pass),"%"))),
          fluidRow(
            column(6, div(class="team-header-h", h_n), div(class="cat-head", "Top Scorers - Pts (Eff)"), render_leader_html(px, h_n, "top"), div(class="cat-head", "Top Blockers"), render_leader_html(px, h_n, "blk"), div(class="cat-head", "Top Servers - KO%"), render_leader_html(px, h_n, "srv"), div(class="cat-head", "Top Passers - Pos%"), render_leader_html(px, h_n, "pass")),
            column(6, div(class="team-header-a", a_n), div(class="cat-head", "Top Scorers - Pts (Eff)"), render_leader_html(px, a_n, "top"), div(class="cat-head", "Top Blockers"), render_leader_html(px, a_n, "blk"), div(class="cat-head", "Top Servers - KO%"), render_leader_html(px, a_n, "srv"), div(class="cat-head", "Top Passers - Pos%"), render_leader_html(px, a_n, "pass"))
          )
      ),
      div(class = "report-page",
          h4(h_n, style="border-left: 3px solid #000; padding-left: 8px; font-size: 14px; margin-top: 0; font-weight: 900;"), render_vnl_box_table(h_stats), br(),
          h4(a_n, style="border-left: 3px solid #d92121; padding-left: 8px; font-size: 14px; margin-top: 0; font-weight: 900;"), render_vnl_box_table(a_stats)),
      div(class = "report-page",
          div(class = "header-bar", div(class = "h-name-head", h_n), div(class = "vs-label-head", "KILL % BREAKDOWN"), div(class = "a-name-head", a_n)),
          tags$table(class="exp-table",
                     tags$thead(tags$tr(tags$th("Phase / Quality"), tags$th(paste(h_n, "DIST | K% | EFF")), tags$th(paste(a_n, "DIST | K% | EFF")))),
                     tags$tbody(
                       tags$tr(class="sub-header-row", tags$td(colspan=3, "Firstball Attack Phase")),
                       tags$tr(tags$td(class="exp-label-col", "Overall Firstball Kill %"), tags$td(paste(h_rec_kill$overall_fb, "|", h_rec_kill$overall_fb_eff)), tags$td(paste(a_rec_kill$overall_fb, "|", a_rec_kill$overall_fb_eff))),
                       tags$tr(tags$td(class="exp-label-col", "Perfect Reception (R#/+)"), tags$td(paste(h_rec_kill$perf$dist, "|", h_rec_kill$perf$kill_pct, "|", h_rec_kill$perf$eff)), tags$td(paste(a_rec_kill$perf$dist, "|", a_rec_kill$perf$kill_pct, "|", a_rec_kill$perf$eff))),
                       tags$tr(tags$td(class="exp-label-col", "Medium Reception (R!)"), tags$td(paste(h_rec_kill$med$dist, "|", h_rec_kill$med$kill_pct, "|", h_rec_kill$med$eff)), tags$td(paste(a_rec_kill$med$dist, "|", a_rec_kill$med$kill_pct, "|", a_rec_kill$med$eff))),
                       tags$tr(tags$td(class="exp-label-col", "Poor Reception (R-)"), tags$td(paste(h_rec_kill$poor$dist, "|", h_rec_kill$poor$kill_pct, "|", h_rec_kill$poor$eff)), tags$td(paste(a_rec_kill$poor$dist, "|", a_rec_kill$poor$kill_pct, "|", a_rec_kill$poor$eff))),
                       
                       tags$tr(class="sub-header-row", tags$td(colspan=3, "Transition Attack Phase")),
                       tags$tr(tags$td(class="exp-label-col", "Overall Transition Kill %"), tags$td(h_tr_kill$overall_tr), tags$td(a_tr_kill$overall_tr))
                     )
          ),
          div(class="cat-head", style="margin-top:15px; font-size: 9px; border-bottom: 2px solid #000;", "Attack Eff By Category"),
          tags$table(class="eff-type-table",
                     tags$thead(tags$tr(tags$th("Attack Category"), tags$th(h_n), tags$th(a_n))),
                     tags$tbody(lapply(1:5, function(i) { tags$tr(tags$td(class="eff-type-label", h_eff_cat[[i]]$cat), tags$td(h_eff_cat[[i]]$val), tags$td(a_eff_cat[[i]]$val)) }))
          ),
          div(class="cat-head", style="margin-top:15px; font-size: 9px; border-bottom: 2px solid #000;", "Rotation Summary"),
          div(class="team-header-h", h_n), render_rotation_table(h_rot),
          div(class="team-header-a", a_n), render_rotation_table(a_rot)
      ),
      div(class = "report-page",
          div(class = "header-bar", div(class = "h-name-head", h_n), div(class = "vs-label-head", "The Triangle"), div(class = "a-name-head", a_n)),
          div(class="triangle-wrapper",
              div(class="triangle-shape"),
              div(class="triangle-text", style=paste0("font-size:", font_sz, ";"), winner_n, span(class="vs-small", "vs"), loser_n),
              div(class="label-box top-label", paste0("Terminal Serves (", fmt_diff(diff_srv), ")")),
              div(class="label-box left-label", paste0("First Ball (", fmt_diff(diff_fb), ")")),
              div(class="label-box right-label", paste0("Transition (", fmt_diff(diff_tr), ")"))
          ),
          div(class="winner-footnote", paste0("* Differentials represent point advantage for match winner (", winner_n, ").")),
          div(class="diag-box", style="margin-top: 20px;",
              p(strong("How to Read the Triangle:")),
              tags$ul(
                tags$li(strong("First Ball Points:"), "Measures who won the initial sideout battle (Kills vs. Errors/Blocks in reception)."),
                tags$li(strong("Transition Points:"), "Shows the point spread during rallies. High values indicate better defense and counter-attacking."),
                tags$li(strong("Terminal Serves:"), "The direct point balance from the service line (Aces vs. Service Errors).")
              )
          )
      ),
      div(class = "report-page",
          div(class = "header-bar", div(class = "h-name-head", h_n), div(class = "vs-label-head", "SET BREAKDOWN"), div(class = "a-name-head", a_n)),
          render_set_breakdown(sb, h_n, a_n),
          div(class="diag-box", style="margin-top: 20px;",
              p(strong("How to Read this Table:")),
              tags$ul(
                tags$li(strong("OPP.E:"), "Points won off the opponent's attack and service errors."),
                tags$li(strong("BLK / ACE / KILL:"), "Points scored directly by that team in each set."),
                tags$li(strong("PS% / SO%:"), "Point Score % (points won on own serve) and Sideout % (points won on opponent's serve)."),
                tags$li(strong("Center column:"), "Final score for that set, highlighted green for the set winner.")
              )
          )
      )
    )
  })
}

shinyApp(ui, server)