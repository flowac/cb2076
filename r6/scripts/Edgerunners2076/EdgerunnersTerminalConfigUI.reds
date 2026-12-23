module Edgerunners2076

// =============================================================================
// Edgerunners 2076 — Apartment Computer Security Override Terminal
// Pure REDscript 1.0.5 (zero Codeware, zero CET, zero NativeSettingsUI).
// Hooks BrowserController directly so all callbacks & private BrowserController
// members are accessed legally with zero helper classes and zero persistent let.
// =============================================================================

@addField(BrowserController)
private let m_er2076ConfigActive: Bool;

@addField(BrowserController)
private let m_er2076HomeTile: ref<inkCanvas>;

@addField(BrowserController)
private let m_er2076HomeTileBorder: wref<inkRectangle>;

@addField(BrowserController)
private let m_er2076HomeTileBg: wref<inkRectangle>;

@addField(BrowserController)
private let m_er2076Panel: ref<inkCanvas>;

@addField(BrowserController)
private let m_er2076ModeLabel: wref<inkText>;

@addField(BrowserController)
private let m_er2076Buttons: array<wref<inkCanvas>>;

@addField(BrowserController)
private let m_er2076BtnBorders: array<wref<inkRectangle>>;

@addField(BrowserController)
private let m_er2076BtnBgs: array<wref<inkRectangle>>;

@addField(BrowserController)
private let m_er2076BtnLabels: array<wref<inkText>>;

@addMethod(BrowserController)
private func Er2076MakeColor(r: Float, g: Float, b: Float, a: Float) -> HDRColor {
  let c: HDRColor;
  c.Red = r;
  c.Green = g;
  c.Blue = b;
  c.Alpha = a;
  return c;
}

@addMethod(BrowserController)
private func Er2076MakeMargin(l: Float, t: Float, r: Float, b: Float) -> inkMargin {
  let m: inkMargin;
  m.left = l;
  m.top = t;
  m.right = r;
  m.bottom = b;
  return m;
}

@addMethod(BrowserController)
private func Er2076MakeVec2(x: Float, y: Float) -> Vector2 {
  let v: Vector2;
  v.X = x;
  v.Y = y;
  return v;
}

@addMethod(BrowserController)
private func Er2076ResolveGameInstance(out gi: GameInstance) -> Bool {
  if !IsDefined(this.m_gameController) {
    return false;
  }
  let comp: ref<Computer> = this.GetOwnerGameObject();
  if !IsDefined(comp) {
    return false;
  }
  gi = comp.GetGame();
  return GameInstance.IsValid(gi);
}

@addMethod(BrowserController)
private func Er2076IsInPlayerApartment() -> Bool {
  let gi: GameInstance;
  if !this.Er2076ResolveGameInstance(gi) {
    return false;
  }
  let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
  let player: ref<GameObject> = IsDefined(ps) ? ps.GetLocalPlayerMainGameObject() : null;
  if !IsDefined(player) {
    return false;
  }
  return EdgerunnersEncounterSystem.GetPlayerApartmentIndex(gi, player) >= 0;
}

@addMethod(BrowserController)
private func Er2076CreateText(parent: ref<inkCompoundWidget>, text: String, fontSize: Int32, style: CName, color: HDRColor, uppercase: Bool) -> ref<inkText> {
  let t: ref<inkText> = new inkText();
  t.SetFontFamily("base\\gameplay\\gui\\fonts\\blender\\blender.inkfontfamily");
  t.SetFontStyle(style);
  t.SetFontSize(fontSize);
  t.SetTintColor(color);
  if uppercase {
    t.SetLetterCase(textLetterCase.UpperCase);
  }
  t.SetText(text);
  t.SetInteractive(false);
  t.Reparent(parent);
  return t;
}

@addMethod(BrowserController)
private func CleanupEdgerunnersConfigUI() -> Void {
  if IsDefined(this.m_er2076HomeTile) {
    this.m_er2076HomeTile.UnregisterFromCallback(n"OnRelease", this, n"OnEr2076HomeTileRelease");
    this.m_er2076HomeTile.UnregisterFromCallback(n"OnHoverOver", this, n"OnEr2076HomeTileHoverOver");
    this.m_er2076HomeTile.UnregisterFromCallback(n"OnHoverOut", this, n"OnEr2076HomeTileHoverOut");
    let tileParent: wref<inkCompoundWidget> = this.m_er2076HomeTile.GetParentWidget() as inkCompoundWidget;
    if IsDefined(tileParent) {
      tileParent.RemoveChild(this.m_er2076HomeTile);
    }
    this.m_er2076HomeTile = null;
  }
  this.m_er2076HomeTileBorder = null;
  this.m_er2076HomeTileBg = null;

  let i: Int32 = 0;
  while i < ArraySize(this.m_er2076Buttons) {
    let btn: wref<inkCanvas> = this.m_er2076Buttons[i];
    if IsDefined(btn) {
      btn.UnregisterFromCallback(n"OnRelease", this, n"OnEr2076TerminalButtonRelease");
      btn.UnregisterFromCallback(n"OnHoverOver", this, n"OnEr2076TerminalButtonHoverOver");
      btn.UnregisterFromCallback(n"OnHoverOut", this, n"OnEr2076TerminalButtonHoverOut");
    }
    i += 1;
  }
  ArrayClear(this.m_er2076Buttons);
  ArrayClear(this.m_er2076BtnBorders);
  ArrayClear(this.m_er2076BtnBgs);
  ArrayClear(this.m_er2076BtnLabels);

  if IsDefined(this.m_er2076Panel) {
    let panelParent: wref<inkCompoundWidget> = this.m_er2076Panel.GetParentWidget() as inkCompoundWidget;
    if IsDefined(panelParent) {
      panelParent.RemoveChild(this.m_er2076Panel);
    }
    this.m_er2076Panel = null;
  }
  this.m_er2076ModeLabel = null;
  this.m_er2076ConfigActive = false;
}

@addMethod(BrowserController)
private func InjectEdgerunnersHomeTile() -> Void {
  if !IsDefined(this.m_currentPage) {
    return;
  }
  if IsDefined(this.m_er2076HomeTile) {
    return;
  }

  let tile: ref<inkCanvas> = new inkCanvas();
  tile.SetName(n"er2076_home_tile");
  tile.SetAnchor(inkEAnchor.TopRight);
  tile.SetAnchorPoint(this.Er2076MakeVec2(1.0, 0.0));
  tile.SetMargin(this.Er2076MakeMargin(0.0, 28.0, 44.0, 0.0));
  tile.SetSize(this.Er2076MakeVec2(370.0, 80.0));
  tile.SetInteractive(true);
  tile.Reparent(this.m_currentPage);

  let border: ref<inkRectangle> = new inkRectangle();
  border.SetAnchor(inkEAnchor.Fill);
  border.SetTintColor(this.Er2076MakeColor(0.18, 0.85, 0.92, 0.92));
  border.SetInteractive(false);
  border.Reparent(tile);

  let bg: ref<inkRectangle> = new inkRectangle();
  bg.SetAnchor(inkEAnchor.Fill);
  bg.SetMargin(this.Er2076MakeMargin(2.0, 2.0, 2.0, 2.0));
  bg.SetTintColor(this.Er2076MakeColor(0.03, 0.08, 0.10, 0.96));
  bg.SetInteractive(false);
  bg.Reparent(tile);

  let leftAccent: ref<inkRectangle> = new inkRectangle();
  leftAccent.SetAnchor(inkEAnchor.LeftFillVerticaly);
  leftAccent.SetMargin(this.Er2076MakeMargin(2.0, 2.0, 0.0, 2.0));
  leftAccent.SetSize(this.Er2076MakeVec2(8.0, 76.0));
  leftAccent.SetTintColor(this.Er2076MakeColor(0.18, 0.92, 0.98, 1.0));
  leftAccent.SetInteractive(false);
  leftAccent.Reparent(tile);

  let col: ref<inkVerticalPanel> = new inkVerticalPanel();
  col.SetAnchor(inkEAnchor.CenterLeft);
  col.SetAnchorPoint(this.Er2076MakeVec2(0.0, 0.5));
  col.SetMargin(this.Er2076MakeMargin(22.0, 0.0, 0.0, 0.0));
  col.SetFitToContent(true);
  col.SetInteractive(false);
  col.Reparent(tile);

  this.Er2076CreateText(col, "SYS // LOCAL SECURITY TERMINAL", 16, n"Medium", this.Er2076MakeColor(0.45, 0.88, 0.94, 0.90), true);
  this.Er2076CreateText(col, "EDGERUNNERS 2076 CONFIG", 24, n"Bold", this.Er2076MakeColor(0.88, 0.99, 1.0, 1.0), true);

  tile.RegisterToCallback(n"OnRelease", this, n"OnEr2076HomeTileRelease");
  tile.RegisterToCallback(n"OnHoverOver", this, n"OnEr2076HomeTileHoverOver");
  tile.RegisterToCallback(n"OnHoverOut", this, n"OnEr2076HomeTileHoverOut");

  this.m_er2076HomeTile = tile;
  this.m_er2076HomeTileBorder = border;
  this.m_er2076HomeTileBg = bg;
}

@addMethod(BrowserController)
protected cb func OnEr2076HomeTileRelease(evt: ref<inkPointerEvent>) -> Bool {
  if !IsDefined(evt) {
    return false;
  }
  if evt.IsAction(n"click") || evt.IsAction(n"tap") {
    evt.Handle();
    this.PlaySound(n"Button", n"OnPress");
    this.LoadWebPage("NETdir://edgerunners2076.sys");
    return true;
  }
  return false;
}

@addMethod(BrowserController)
protected cb func OnEr2076HomeTileHoverOver(evt: ref<inkPointerEvent>) -> Bool {
  this.PlaySound(n"Button", n"OnHoverOver");
  if IsDefined(this.m_er2076HomeTileBorder) {
    this.m_er2076HomeTileBorder.SetTintColor(this.Er2076MakeColor(0.45, 1.0, 1.0, 1.0));
  }
  if IsDefined(this.m_er2076HomeTileBg) {
    this.m_er2076HomeTileBg.SetTintColor(this.Er2076MakeColor(0.06, 0.18, 0.22, 0.98));
  }
  return true;
}

@addMethod(BrowserController)
protected cb func OnEr2076HomeTileHoverOut(evt: ref<inkPointerEvent>) -> Bool {
  if IsDefined(this.m_er2076HomeTileBorder) {
    this.m_er2076HomeTileBorder.SetTintColor(this.Er2076MakeColor(0.18, 0.85, 0.92, 0.92));
  }
  if IsDefined(this.m_er2076HomeTileBg) {
    this.m_er2076HomeTileBg.SetTintColor(this.Er2076MakeColor(0.03, 0.08, 0.10, 0.96));
  }
  return true;
}

@addMethod(BrowserController)
private func Er2076CreatePillButton(parent: ref<inkCompoundWidget>, btnName: CName, labelText: String, width: Float, height: Float) -> ref<inkCanvas> {
  let pill: ref<inkCanvas> = new inkCanvas();
  pill.SetName(btnName);
  pill.SetSize(this.Er2076MakeVec2(width, height));
  pill.SetInteractive(true);
  pill.Reparent(parent);

  let border: ref<inkRectangle> = new inkRectangle();
  border.SetAnchor(inkEAnchor.Fill);
  border.SetTintColor(this.Er2076MakeColor(0.18, 0.85, 0.92, 0.95));
  border.SetInteractive(false);
  border.Reparent(pill);

  let bg: ref<inkRectangle> = new inkRectangle();
  bg.SetAnchor(inkEAnchor.Fill);
  bg.SetMargin(this.Er2076MakeMargin(2.0, 2.0, 2.0, 2.0));
  bg.SetTintColor(this.Er2076MakeColor(0.04, 0.14, 0.17, 0.96));
  bg.SetInteractive(false);
  bg.Reparent(pill);

  let lbl: ref<inkText> = this.Er2076CreateText(pill, labelText, 24, n"Bold", this.Er2076MakeColor(0.86, 0.99, 1.0, 1.0), true);
  lbl.SetAnchor(inkEAnchor.Centered);
  lbl.SetAnchorPoint(this.Er2076MakeVec2(0.5, 0.5));

  pill.RegisterToCallback(n"OnRelease", this, n"OnEr2076TerminalButtonRelease");
  pill.RegisterToCallback(n"OnHoverOver", this, n"OnEr2076TerminalButtonHoverOver");
  pill.RegisterToCallback(n"OnHoverOut", this, n"OnEr2076TerminalButtonHoverOut");

  ArrayPush(this.m_er2076Buttons, pill);
  ArrayPush(this.m_er2076BtnBorders, border);
  ArrayPush(this.m_er2076BtnBgs, bg);
  ArrayPush(this.m_er2076BtnLabels, lbl);
  return pill;
}

@addMethod(BrowserController)
private func Er2076CreateToggleRow(parent: ref<inkCompoundWidget>, rowIndex: Int32, title: String, subtitle: String, btnName: CName) -> Void {
  let row: ref<inkCanvas> = new inkCanvas();
  row.SetSize(this.Er2076MakeVec2(1260.0, 108.0));
  row.SetMargin(this.Er2076MakeMargin(0.0, 0.0, 0.0, 12.0));
  row.SetInteractive(false);
  row.Reparent(parent);

  let rowBorder: ref<inkRectangle> = new inkRectangle();
  rowBorder.SetAnchor(inkEAnchor.Fill);
  rowBorder.SetTintColor(this.Er2076MakeColor(0.11, 0.42, 0.48, 0.78));
  rowBorder.SetInteractive(false);
  rowBorder.Reparent(row);

  let rowBg: ref<inkRectangle> = new inkRectangle();
  rowBg.SetAnchor(inkEAnchor.Fill);
  rowBg.SetMargin(this.Er2076MakeMargin(1.0, 1.0, 1.0, 1.0));
  rowBg.SetTintColor(this.Er2076MakeColor(0.03, 0.065, 0.08, 0.96));
  rowBg.SetInteractive(false);
  rowBg.Reparent(row);

  let accent: ref<inkRectangle> = new inkRectangle();
  accent.SetAnchor(inkEAnchor.LeftFillVerticaly);
  accent.SetMargin(this.Er2076MakeMargin(1.0, 1.0, 0.0, 1.0));
  accent.SetSize(this.Er2076MakeVec2(7.0, 106.0));
  accent.SetTintColor(this.Er2076MakeColor(0.16, 0.80, 0.88, 0.95));
  accent.SetInteractive(false);
  accent.Reparent(row);

  let textCol: ref<inkVerticalPanel> = new inkVerticalPanel();
  textCol.SetAnchor(inkEAnchor.CenterLeft);
  textCol.SetAnchorPoint(this.Er2076MakeVec2(0.0, 0.5));
  textCol.SetMargin(this.Er2076MakeMargin(26.0, 0.0, 0.0, 0.0));
  textCol.SetFitToContent(true);
  textCol.SetInteractive(false);
  textCol.Reparent(row);

  let idxLabel: String = s"0\(rowIndex + 1) // \(title)";
  this.Er2076CreateText(textCol, idxLabel, 26, n"Bold", this.Er2076MakeColor(0.88, 0.98, 1.0, 1.0), true);
  let sub: ref<inkText> = this.Er2076CreateText(textCol, subtitle, 20, n"Medium", this.Er2076MakeColor(0.56, 0.78, 0.84, 0.92), false);
  sub.SetMargin(this.Er2076MakeMargin(0.0, 4.0, 0.0, 0.0));

  let pill: ref<inkCanvas> = this.Er2076CreatePillButton(row, btnName, "[ ACTIVE ]", 230.0, 56.0);
  pill.SetAnchor(inkEAnchor.CenterRight);
  pill.SetAnchorPoint(this.Er2076MakeVec2(1.0, 0.5));
  pill.SetMargin(this.Er2076MakeMargin(0.0, 0.0, 24.0, 0.0));
}

@addMethod(BrowserController)
private func BuildEdgerunnersConfigPanel() -> Void {
  let rootComp: ref<inkCompoundWidget> = inkWidgetRef.Get(this.m_pageContentRoot) as inkCompoundWidget;
  if !IsDefined(rootComp) {
    return;
  }

  let root: ref<inkCanvas> = new inkCanvas();
  root.SetName(n"er2076_config_panel");
  root.SetAnchor(inkEAnchor.Fill);
  root.SetInteractive(false);
  root.Reparent(rootComp);
  this.m_er2076Panel = root;

  let backdrop: ref<inkRectangle> = new inkRectangle();
  backdrop.SetAnchor(inkEAnchor.Fill);
  backdrop.SetTintColor(this.Er2076MakeColor(0.02, 0.04, 0.05, 0.99));
  backdrop.SetInteractive(false);
  backdrop.Reparent(root);

  // Centered 1320x820 terminal frame (safe for both 16:9 and 21:9 apartment monitors).
  let frame: ref<inkCanvas> = new inkCanvas();
  frame.SetAnchor(inkEAnchor.Centered);
  frame.SetAnchorPoint(this.Er2076MakeVec2(0.5, 0.5));
  frame.SetSize(this.Er2076MakeVec2(1320.0, 820.0));
  frame.SetInteractive(false);
  frame.Reparent(root);

  let outerBorder: ref<inkRectangle> = new inkRectangle();
  outerBorder.SetAnchor(inkEAnchor.Fill);
  outerBorder.SetTintColor(this.Er2076MakeColor(0.18, 0.86, 0.94, 0.95));
  outerBorder.SetInteractive(false);
  outerBorder.Reparent(frame);

  let innerBg: ref<inkRectangle> = new inkRectangle();
  innerBg.SetAnchor(inkEAnchor.Fill);
  innerBg.SetMargin(this.Er2076MakeMargin(2.0, 2.0, 2.0, 2.0));
  innerBg.SetTintColor(this.Er2076MakeColor(0.025, 0.055, 0.068, 0.99));
  innerBg.SetInteractive(false);
  innerBg.Reparent(frame);

  let body: ref<inkVerticalPanel> = new inkVerticalPanel();
  body.SetAnchor(inkEAnchor.TopCenter);
  body.SetAnchorPoint(this.Er2076MakeVec2(0.5, 0.0));
  body.SetMargin(this.Er2076MakeMargin(0.0, 20.0, 0.0, 0.0));
  body.SetFitToContent(true);
  body.SetInteractive(false);
  body.Reparent(frame);

  // --- Header Bar ---
  let header: ref<inkCanvas> = new inkCanvas();
  header.SetSize(this.Er2076MakeVec2(1260.0, 68.0));
  header.SetMargin(this.Er2076MakeMargin(0.0, 0.0, 0.0, 14.0));
  header.SetInteractive(false);
  header.Reparent(body);

  let headerBg: ref<inkRectangle> = new inkRectangle();
  headerBg.SetAnchor(inkEAnchor.Fill);
  headerBg.SetTintColor(this.Er2076MakeColor(0.05, 0.16, 0.20, 0.95));
  headerBg.SetInteractive(false);
  headerBg.Reparent(header);

  let headerTitle: ref<inkText> = this.Er2076CreateText(
    header,
    "SYS://EDGERUNNERS_2076  //  SECURITY OVERRIDE TERMINAL",
    30,
    n"Bold",
    this.Er2076MakeColor(0.45, 0.98, 1.0, 1.0),
    true
  );
  headerTitle.SetAnchor(inkEAnchor.CenterLeft);
  headerTitle.SetAnchorPoint(this.Er2076MakeVec2(0.0, 0.5));
  headerTitle.SetMargin(this.Er2076MakeMargin(22.0, 0.0, 0.0, 0.0));

  let returnBtn: ref<inkCanvas> = this.Er2076CreatePillButton(header, n"er2076_btn_return", "[ < RETURN ]", 210.0, 48.0);
  returnBtn.SetAnchor(inkEAnchor.CenterRight);
  returnBtn.SetAnchorPoint(this.Er2076MakeVec2(1.0, 0.5));
  returnBtn.SetMargin(this.Er2076MakeMargin(0.0, 0.0, 16.0, 0.0));

  // --- Master Preset Bar ---
  let presetBar: ref<inkCanvas> = new inkCanvas();
  presetBar.SetSize(this.Er2076MakeVec2(1260.0, 84.0));
  presetBar.SetMargin(this.Er2076MakeMargin(0.0, 0.0, 0.0, 16.0));
  presetBar.SetInteractive(false);
  presetBar.Reparent(body);

  let presetBorder: ref<inkRectangle> = new inkRectangle();
  presetBorder.SetAnchor(inkEAnchor.Fill);
  presetBorder.SetTintColor(this.Er2076MakeColor(0.14, 0.62, 0.70, 0.85));
  presetBorder.SetInteractive(false);
  presetBorder.Reparent(presetBar);

  let presetBg: ref<inkRectangle> = new inkRectangle();
  presetBg.SetAnchor(inkEAnchor.Fill);
  presetBg.SetMargin(this.Er2076MakeMargin(1.0, 1.0, 1.0, 1.0));
  presetBg.SetTintColor(this.Er2076MakeColor(0.035, 0.09, 0.11, 0.96));
  presetBg.SetInteractive(false);
  presetBg.Reparent(presetBar);

  let modeCol: ref<inkVerticalPanel> = new inkVerticalPanel();
  modeCol.SetAnchor(inkEAnchor.CenterLeft);
  modeCol.SetAnchorPoint(this.Er2076MakeVec2(0.0, 0.5));
  modeCol.SetMargin(this.Er2076MakeMargin(22.0, 0.0, 0.0, 0.0));
  modeCol.SetFitToContent(true);
  modeCol.SetInteractive(false);
  modeCol.Reparent(presetBar);

  this.Er2076CreateText(modeCol, "MASTER DIFFICULTY PROFILE", 16, n"Medium", this.Er2076MakeColor(0.55, 0.80, 0.85, 0.90), true);
  this.m_er2076ModeLabel = this.Er2076CreateText(modeCol, "MODE: MASOCHIST", 28, n"Bold", this.Er2076MakeColor(0.96, 0.36, 0.36, 1.0), true);

  let presetBtns: ref<inkHorizontalPanel> = new inkHorizontalPanel();
  presetBtns.SetAnchor(inkEAnchor.CenterRight);
  presetBtns.SetAnchorPoint(this.Er2076MakeVec2(1.0, 0.5));
  presetBtns.SetMargin(this.Er2076MakeMargin(0.0, 0.0, 20.0, 0.0));
  presetBtns.SetFitToContent(true);
  presetBtns.SetInteractive(false);
  presetBtns.Reparent(presetBar);

  let masoBtn: ref<inkCanvas> = this.Er2076CreatePillButton(presetBtns, n"er2076_btn_preset_masochist", "[ MASOCHIST ]", 240.0, 52.0);
  masoBtn.SetMargin(this.Er2076MakeMargin(0.0, 0.0, 16.0, 0.0));
  this.Er2076CreatePillButton(presetBtns, n"er2076_btn_preset_casual", "[ FILTHY CASUAL ]", 265.0, 52.0);

  // --- 4 Camera / Turret-Style Subsystem Toggle Rows ---
  this.Er2076CreateToggleRow(
    body,
    0,
    "EMBERS ELEVATOR TRAP",
    "Faraday netrunner trace and elevator halt at Embers (BYPASSED lets V ride normally).",
    n"er2076_btn_toggle_0"
  );
  this.Er2076CreateToggleRow(
    body,
    1,
    "MORTAL ROMANCES & KEY NPCS",
    "Panam, Judy, River, Kerry, Mitch & Ozob mortality (BYPASSED protects & restores).",
    n"er2076_btn_toggle_1"
  );
  this.Er2076CreateToggleRow(
    body,
    2,
    "APARTMENT MAXTAC RAIDS",
    "High-cyberpsycho and Ozob apartment MaxTac breach squads (BYPASSED cancels raids).",
    n"er2076_btn_toggle_2"
  );
  this.Er2076CreateToggleRow(
    body,
    3,
    "MORTAL VENDORS",
    "Ripperdocs, Viktor, Misty & shop vendor mortality (keeps safe-zone weapons unlocked).",
    n"er2076_btn_toggle_3"
  );

  // --- Honest Footer Notice ---
  let footer: ref<inkCanvas> = new inkCanvas();
  footer.SetSize(this.Er2076MakeVec2(1260.0, 76.0));
  footer.SetMargin(this.Er2076MakeMargin(0.0, 6.0, 0.0, 0.0));
  footer.SetInteractive(false);
  footer.Reparent(body);

  let footerBg: ref<inkRectangle> = new inkRectangle();
  footerBg.SetAnchor(inkEAnchor.Fill);
  footerBg.SetTintColor(this.Er2076MakeColor(0.02, 0.05, 0.06, 0.90));
  footerBg.SetInteractive(false);
  footerBg.Reparent(footer);

  let footerText: ref<inkText> = this.Er2076CreateText(
    footer,
    "NOTE: Killed bodies do not stand up in place - leave/revisit area or reload for vendors/Ozob (romances respawn via spawners). Already-Failed quests stay Failed; pre-update deaths lack romance snapshots.",
    18,
    n"Medium",
    this.Er2076MakeColor(0.60, 0.76, 0.80, 0.88),
    false
  );
  footerText.SetAnchor(inkEAnchor.CenterLeft);
  footerText.SetAnchorPoint(this.Er2076MakeVec2(0.0, 0.5));
  footerText.SetMargin(this.Er2076MakeMargin(16.0, 0.0, 16.0, 0.0));
  footerText.SetWrapping(true, 1228.0);

  this.RefreshEdgerunnersConfigUI();
}

@addMethod(BrowserController)
private func Er2076FindButtonIndex(btnName: CName) -> Int32 {
  let i: Int32 = 0;
  while i < ArraySize(this.m_er2076Buttons) {
    let b: wref<inkCanvas> = this.m_er2076Buttons[i];
    if IsDefined(b) && Equals(b.GetName(), btnName) {
      return i;
    }
    i += 1;
  }
  return -1;
}

@addMethod(BrowserController)
private func Er2076StyleButton(idx: Int32, borderCol: HDRColor, bgCol: HDRColor, textCol: HDRColor, label: String) -> Void {
  if idx < 0 || idx >= ArraySize(this.m_er2076Buttons) {
    return;
  }
  let border: wref<inkRectangle> = this.m_er2076BtnBorders[idx];
  let bg: wref<inkRectangle> = this.m_er2076BtnBgs[idx];
  let lbl: wref<inkText> = this.m_er2076BtnLabels[idx];
  if IsDefined(border) { border.SetTintColor(borderCol); }
  if IsDefined(bg) { bg.SetTintColor(bgCol); }
  if IsDefined(lbl) {
    lbl.SetTintColor(textCol);
    if !Equals(label, "") {
      lbl.SetText(label);
    }
  }
}

@addMethod(BrowserController)
private func Er2076RefreshSingleButton(btnName: CName, hovered: Bool) -> Void {
  let gi: GameInstance;
  if !this.Er2076ResolveGameInstance(gi) {
    return;
  }
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  if !IsDefined(qs) {
    return;
  }
  let idx: Int32 = this.Er2076FindButtonIndex(btnName);
  if idx < 0 {
    return;
  }

  let boost: Float = hovered ? 0.14 : 0.0;
  if Equals(btnName, n"er2076_btn_return") {
    this.Er2076StyleButton(
      idx,
      this.Er2076MakeColor(0.22 + boost, 0.84 + boost, 0.92, 0.96),
      this.Er2076MakeColor(0.04 + boost * 0.5, 0.14 + boost, 0.18 + boost, 0.96),
      this.Er2076MakeColor(0.88, 0.99, 1.0, 1.0),
      "[ < RETURN ]"
    );
    return;
  }

  let f0: Bool = qs.GetFact(EdgerunnersFacts.CfgEmbersTrapOff()) != 0;
  let f1: Bool = qs.GetFact(EdgerunnersFacts.CfgMortalRomancesOff()) != 0;
  let f2: Bool = qs.GetFact(EdgerunnersFacts.CfgAptMaxTacOff()) != 0;
  let f3: Bool = qs.GetFact(EdgerunnersFacts.CfgMortalVendorsOff()) != 0;

  if Equals(btnName, n"er2076_btn_preset_masochist") {
    let isMaso: Bool = !f0 && !f1 && !f2 && !f3;
    if isMaso {
      this.Er2076StyleButton(
        idx,
        this.Er2076MakeColor(1.0, 0.34 + boost, 0.34 + boost, 1.0),
        this.Er2076MakeColor(0.32 + boost, 0.06, 0.08, 0.98),
        this.Er2076MakeColor(1.0, 0.88, 0.88, 1.0),
        "[ MASOCHIST ]"
      );
    } else {
      this.Er2076StyleButton(
        idx,
        this.Er2076MakeColor(0.62 + boost, 0.24 + boost, 0.26 + boost, 0.88),
        this.Er2076MakeColor(0.10 + boost * 0.6, 0.04, 0.05, 0.95),
        this.Er2076MakeColor(0.84, 0.64, 0.66, 0.95),
        "[ MASOCHIST ]"
      );
    }
    return;
  }

  if Equals(btnName, n"er2076_btn_preset_casual") {
    let isCasual: Bool = f0 && f1 && f2 && f3;
    if isCasual {
      this.Er2076StyleButton(
        idx,
        this.Er2076MakeColor(0.30 + boost, 0.98, 0.92, 1.0),
        this.Er2076MakeColor(0.06 + boost * 0.5, 0.28 + boost, 0.26 + boost, 0.98),
        this.Er2076MakeColor(0.90, 1.0, 0.98, 1.0),
        "[ FILTHY CASUAL ]"
      );
    } else {
      this.Er2076StyleButton(
        idx,
        this.Er2076MakeColor(0.20 + boost, 0.66 + boost, 0.72 + boost, 0.88),
        this.Er2076MakeColor(0.04 + boost * 0.4, 0.12 + boost * 0.6, 0.15 + boost * 0.6, 0.95),
        this.Er2076MakeColor(0.70, 0.90, 0.94, 0.95),
        "[ FILTHY CASUAL ]"
      );
    }
    return;
  }

  let bypassed: Bool = false;
  if Equals(btnName, n"er2076_btn_toggle_0") { bypassed = f0; }
  else if Equals(btnName, n"er2076_btn_toggle_1") { bypassed = f1; }
  else if Equals(btnName, n"er2076_btn_toggle_2") { bypassed = f2; }
  else if Equals(btnName, n"er2076_btn_toggle_3") { bypassed = f3; }

  if !bypassed {
    this.Er2076StyleButton(
      idx,
      this.Er2076MakeColor(0.20 + boost, 0.90 + boost * 0.5, 0.96, 1.0),
      this.Er2076MakeColor(0.04 + boost * 0.4, 0.22 + boost, 0.26 + boost, 0.98),
      this.Er2076MakeColor(0.84, 1.0, 1.0, 1.0),
      "[ ACTIVE ]"
    );
  } else {
    this.Er2076StyleButton(
      idx,
      this.Er2076MakeColor(0.92 + boost * 0.5, 0.58 + boost * 0.5, 0.22, 0.95),
      this.Er2076MakeColor(0.22 + boost * 0.6, 0.12 + boost * 0.4, 0.04, 0.96),
      this.Er2076MakeColor(1.0, 0.82, 0.48, 1.0),
      "[ BYPASSED ]"
    );
  }
}

@addMethod(BrowserController)
private func RefreshEdgerunnersConfigUI() -> Void {
  let gi: GameInstance;
  if !this.Er2076ResolveGameInstance(gi) {
    return;
  }
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  if !IsDefined(qs) {
    return;
  }

  let f0: Bool = qs.GetFact(EdgerunnersFacts.CfgEmbersTrapOff()) != 0;
  let f1: Bool = qs.GetFact(EdgerunnersFacts.CfgMortalRomancesOff()) != 0;
  let f2: Bool = qs.GetFact(EdgerunnersFacts.CfgAptMaxTacOff()) != 0;
  let f3: Bool = qs.GetFact(EdgerunnersFacts.CfgMortalVendorsOff()) != 0;

  if IsDefined(this.m_er2076ModeLabel) {
    if !f0 && !f1 && !f2 && !f3 {
      this.m_er2076ModeLabel.SetText("MODE: MASOCHIST");
      this.m_er2076ModeLabel.SetTintColor(this.Er2076MakeColor(0.98, 0.36, 0.36, 1.0));
    } else if f0 && f1 && f2 && f3 {
      this.m_er2076ModeLabel.SetText("MODE: FILTHY CASUAL");
      this.m_er2076ModeLabel.SetTintColor(this.Er2076MakeColor(0.32, 0.98, 0.90, 1.0));
    } else {
      this.m_er2076ModeLabel.SetText("MODE: CUSTOM");
      this.m_er2076ModeLabel.SetTintColor(this.Er2076MakeColor(0.98, 0.78, 0.30, 1.0));
    }
  }

  let i: Int32 = 0;
  while i < ArraySize(this.m_er2076Buttons) {
    let b: wref<inkCanvas> = this.m_er2076Buttons[i];
    if IsDefined(b) {
      this.Er2076RefreshSingleButton(b.GetName(), false);
    }
    i += 1;
  }
}

@addMethod(BrowserController)
private func ApplyEdgerunnersToggleSideEffects(gi: GameInstance, rowIdx: Int32, disabled: Bool) -> Void {
  if rowIdx == 1 {
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if IsDefined(mortSys) {
      mortSys.ApplyMortalRomancesToggle(gi, disabled);
    }
  } else if rowIdx == 2 {
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSys) {
      encSys.ApplyAptMaxTacToggle(gi, disabled);
    }
  } else if rowIdx == 3 {
    let mortSysV: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if IsDefined(mortSysV) {
      mortSysV.ApplyMortalVendorsToggle(gi, disabled);
    }
  }
}

@addMethod(BrowserController)
protected cb func OnEr2076TerminalButtonRelease(evt: ref<inkPointerEvent>) -> Bool {
  if !IsDefined(evt) {
    return false;
  }
  if !evt.IsAction(n"click") && !evt.IsAction(n"tap") {
    return false;
  }
  let target: wref<inkWidget> = evt.GetCurrentTarget();
  if !IsDefined(target) {
    return false;
  }
  evt.Handle();
  this.PlaySound(n"Button", n"OnPress");

  let btnName: CName = target.GetName();
  if Equals(btnName, n"er2076_btn_return") {
    this.LoadWebPage(this.m_defaultDevicePage);
    return true;
  }

  let gi: GameInstance;
  if !this.Er2076ResolveGameInstance(gi) {
    return true;
  }
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  if !IsDefined(qs) {
    return true;
  }

  if Equals(btnName, n"er2076_btn_preset_masochist") {
    qs.SetFact(EdgerunnersFacts.CfgEmbersTrapOff(), 0);
    qs.SetFact(EdgerunnersFacts.CfgMortalRomancesOff(), 0);
    qs.SetFact(EdgerunnersFacts.CfgAptMaxTacOff(), 0);
    qs.SetFact(EdgerunnersFacts.CfgMortalVendorsOff(), 0);
    this.ApplyEdgerunnersToggleSideEffects(gi, 1, false);
    this.ApplyEdgerunnersToggleSideEffects(gi, 2, false);
    this.ApplyEdgerunnersToggleSideEffects(gi, 3, false);
    this.RefreshEdgerunnersConfigUI();
    return true;
  }

  if Equals(btnName, n"er2076_btn_preset_casual") {
    qs.SetFact(EdgerunnersFacts.CfgEmbersTrapOff(), 1);
    qs.SetFact(EdgerunnersFacts.CfgMortalRomancesOff(), 1);
    qs.SetFact(EdgerunnersFacts.CfgAptMaxTacOff(), 1);
    qs.SetFact(EdgerunnersFacts.CfgMortalVendorsOff(), 1);
    this.ApplyEdgerunnersToggleSideEffects(gi, 1, true);
    this.ApplyEdgerunnersToggleSideEffects(gi, 2, true);
    this.ApplyEdgerunnersToggleSideEffects(gi, 3, true);
    this.RefreshEdgerunnersConfigUI();
    return true;
  }

  if Equals(btnName, n"er2076_btn_toggle_0") {
    let next0: Int32 = qs.GetFact(EdgerunnersFacts.CfgEmbersTrapOff()) != 0 ? 0 : 1;
    qs.SetFact(EdgerunnersFacts.CfgEmbersTrapOff(), next0);
    this.RefreshEdgerunnersConfigUI();
    return true;
  }
  if Equals(btnName, n"er2076_btn_toggle_1") {
    let next1: Int32 = qs.GetFact(EdgerunnersFacts.CfgMortalRomancesOff()) != 0 ? 0 : 1;
    qs.SetFact(EdgerunnersFacts.CfgMortalRomancesOff(), next1);
    this.ApplyEdgerunnersToggleSideEffects(gi, 1, next1 != 0);
    this.RefreshEdgerunnersConfigUI();
    return true;
  }
  if Equals(btnName, n"er2076_btn_toggle_2") {
    let next2: Int32 = qs.GetFact(EdgerunnersFacts.CfgAptMaxTacOff()) != 0 ? 0 : 1;
    qs.SetFact(EdgerunnersFacts.CfgAptMaxTacOff(), next2);
    this.ApplyEdgerunnersToggleSideEffects(gi, 2, next2 != 0);
    this.RefreshEdgerunnersConfigUI();
    return true;
  }
  if Equals(btnName, n"er2076_btn_toggle_3") {
    let next3: Int32 = qs.GetFact(EdgerunnersFacts.CfgMortalVendorsOff()) != 0 ? 0 : 1;
    qs.SetFact(EdgerunnersFacts.CfgMortalVendorsOff(), next3);
    this.ApplyEdgerunnersToggleSideEffects(gi, 3, next3 != 0);
    this.RefreshEdgerunnersConfigUI();
    return true;
  }
  return true;
}

@addMethod(BrowserController)
protected cb func OnEr2076TerminalButtonHoverOver(evt: ref<inkPointerEvent>) -> Bool {
  if !IsDefined(evt) {
    return false;
  }
  let target: wref<inkWidget> = evt.GetCurrentTarget();
  if IsDefined(target) {
    this.PlaySound(n"Button", n"OnHoverOver");
    this.Er2076RefreshSingleButton(target.GetName(), true);
  }
  return true;
}

@addMethod(BrowserController)
protected cb func OnEr2076TerminalButtonHoverOut(evt: ref<inkPointerEvent>) -> Bool {
  if !IsDefined(evt) {
    return false;
  }
  let target: wref<inkWidget> = evt.GetCurrentTarget();
  if IsDefined(target) {
    this.Er2076RefreshSingleButton(target.GetName(), false);
  }
  return true;
}

// =============================================================================
// BrowserController Lifecycle Wraps
// =============================================================================

@wrapMethod(BrowserController)
protected cb func OnPageSpawned(widget: ref<inkWidget>, userData: ref<IScriptable>) -> Bool {
  let res: Bool = wrappedMethod(widget, userData);
  if IsDefined(this.m_currentRequestedPage)
    && IsDefined(this.m_currentPage)
    && Equals(this.m_currentRequestedPage.GetAddress(), this.m_defaultDevicePage)
    && this.Er2076IsInPlayerApartment() {
    this.InjectEdgerunnersHomeTile();
  }
  return res;
}

@wrapMethod(BrowserController)
private func LoadWebPage(const address: script_ref<String>) -> Void {
  if Equals(Deref(address), "NETdir://edgerunners2076.sys") {
    if IsDefined(this.m_webPageSpawnRequest) {
      this.m_webPageSpawnRequest.Cancel();
      this.m_webPageSpawnRequest = null;
    }
    this.UnloadCurrentWebsite();
    this.m_currentPage = null;
    this.m_currentRequestedPage = null;
    inkWidgetRef.SetVisible(this.m_spinnerContentRoot, false);
    inkTextRef.SetText(this.m_addressText, "NETdir://edgerunners2076.sys");
    this.BuildEdgerunnersConfigPanel();
    this.m_er2076ConfigActive = true;
    return;
  }
  wrappedMethod(address);
}

@wrapMethod(BrowserController)
private func UnloadCurrentWebsite() -> Void {
  this.CleanupEdgerunnersConfigUI();
  wrappedMethod();
}

@wrapMethod(BrowserController)
public func SetWebsiteData() -> Void {
  if this.m_er2076ConfigActive {
    return;
  }
  wrappedMethod();
}

@addMethod(BrowserController)
protected cb func OnUninitialize() -> Bool {
  this.CleanupEdgerunnersConfigUI();
  return true;
}
