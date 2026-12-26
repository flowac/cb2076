module Edgerunners2076

// =============================================================================
// Edgerunners 2076 — Apartment Computer OS Security Override Tab ("2076 CONFIG")
// Pure REDscript 1.0.5 (zero Codeware, zero CET, zero NativeSettingsUI).
// Injects a native Computer OS tab between MESSAGES and NET on all 5 of V's
// apartment computers via ComputerControllerPS + ComputerMainLayoutWidgetController
// + ComputerInkGameController, with rendered inkRectangle hit targets handling
// click / click_devices / tap (mouse + gamepad).
// =============================================================================

// -----------------------------------------------------------------------------
// 1. ComputerControllerPS — Inject "2076 CONFIG" Tab Before "internet" (NET)
// -----------------------------------------------------------------------------

@addMethod(ComputerControllerPS)
private func InjectEr2076ConfigButton(pkgs: array<SComputerMenuButtonWidgetPackage>) -> array<SComputerMenuButtonWidgetPackage> {
  if ArraySize(pkgs) == 0 {
    return pkgs;
  }
  let gi: GameInstance = this.GetGameInstance();
  if !GameInstance.IsValid(gi) {
    return pkgs;
  }
  let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
  let player: ref<GameObject> = IsDefined(ps) ? ps.GetLocalPlayerMainGameObject() : null;
  if !IsDefined(player) || EdgerunnersEncounterSystem.GetPlayerApartmentIndex(gi, player) < 0 {
    return pkgs;
  }

  // Avoid duplicate injection if already present.
  let k: Int32 = 0;
  let internetIdx: Int32 = -1;
  while k < ArraySize(pkgs) {
    if Equals(pkgs[k].widgetName, "er2076_config") {
      return pkgs;
    }
    if Equals(pkgs[k].widgetName, "internet") {
      internetIdx = k;
    }
    k += 1;
  }

  let cfgPkg: SComputerMenuButtonWidgetPackage = pkgs[0];
  cfgPkg.widgetName = "er2076_config";
  cfgPkg.displayName = "2076 CONFIG";
  cfgPkg.counter = 0;
  cfgPkg.ownerID = this.GetID();
  cfgPkg.iconID = n"iconNetwork";

  if internetIdx >= 0 {
    ArrayInsert(pkgs, internetIdx, cfgPkg);
  } else {
    ArrayPush(pkgs, cfgPkg);
  }
  return pkgs;
}

@wrapMethod(ComputerControllerPS)
public func GetMenuButtonWidgets() -> array<SComputerMenuButtonWidgetPackage> {
  return this.InjectEr2076ConfigButton(wrappedMethod());
}

@wrapMethod(ComputerControllerPS)
public func GetMainMenuButtonWidgets() -> array<SComputerMenuButtonWidgetPackage> {
  return this.InjectEr2076ConfigButton(wrappedMethod());
}

// -----------------------------------------------------------------------------
// 2. ComputerMainLayoutWidgetController — Tab Ordering & Panel Window Lifecycle
// -----------------------------------------------------------------------------

@addField(ComputerMainLayoutWidgetController)
private let m_er2076PendingOpen: Bool;

@addField(ComputerMainLayoutWidgetController)
private let m_er2076Panel: ref<inkFlex>;

@addField(ComputerMainLayoutWidgetController)
private let m_er2076OwnerController: wref<ComputerInkGameController>;

@wrapMethod(ComputerMainLayoutWidgetController)
protected cb func OnMenuButtonWidgetSpawned(widget: ref<inkWidget>, userData: ref<IScriptable>) -> Bool {
  let res: Bool = wrappedMethod(widget, userData);
  let parent: ref<inkCompoundWidget> = inkWidgetRef.Get(this.m_menuButtonList) as inkCompoundWidget;
  if !IsDefined(parent) {
    return res;
  }
  let cfgWidget: wref<inkWidget> = null;
  let internetWidget: wref<inkWidget> = null;
  let i: Int32 = 0;
  while i < ArraySize(this.m_computerMenuButtonWidgetsData) {
    let pkg: SComputerMenuButtonWidgetPackage = this.m_computerMenuButtonWidgetsData[i];
    if Equals(pkg.widgetName, "er2076_config") {
      cfgWidget = pkg.widget;
    } else if Equals(pkg.widgetName, "internet") {
      internetWidget = pkg.widget;
    }
    i += 1;
  }
  if IsDefined(cfgWidget) && IsDefined(internetWidget) {
    let numChildren: Int32 = parent.GetNumChildren();
    let cfgIdx: Int32 = -1;
    let netIdx: Int32 = -1;
    let c: Int32 = 0;
    while c < numChildren {
      let ch: wref<inkWidget> = parent.GetWidgetByIndex(c);
      if ch == cfgWidget {
        cfgIdx = c;
      } else if ch == internetWidget {
        netIdx = c;
      }
      c += 1;
    }
    if cfgIdx >= 0 && netIdx >= 0 && cfgIdx > netIdx {
      parent.ReorderChild(cfgWidget, netIdx);
    }
  }
  return res;
}

@addMethod(ComputerMainLayoutWidgetController)
public func IsEr2076PanelVisible() -> Bool {
  return IsDefined(this.m_er2076Panel) && this.m_er2076Panel.IsVisible();
}

@addMethod(ComputerMainLayoutWidgetController)
public func HideEr2076Config() -> Void {
  this.m_er2076PendingOpen = false;
  if IsDefined(this.m_er2076Panel) {
    this.m_er2076Panel.SetVisible(false);
  }
}

@addMethod(ComputerMainLayoutWidgetController)
public func CleanupEr2076Panel() -> Void {
  this.m_er2076PendingOpen = false;
  if IsDefined(this.m_er2076Panel) {
    let panelParent: wref<inkCompoundWidget> = this.m_er2076Panel.GetParentWidget() as inkCompoundWidget;
    if IsDefined(panelParent) {
      panelParent.RemoveChild(this.m_er2076Panel);
    }
    this.m_er2076Panel = null;
  }
  this.m_er2076OwnerController = null;
}

@addMethod(ComputerMainLayoutWidgetController)
private func EnsureEr2076WindowExpanded() -> Void {
  let oneScale: Vector2;
  oneScale.X = 1.0;
  oneScale.Y = 1.0;
  let winW: wref<inkWidget> = this.GetWindowContainer();
  if !IsDefined(winW) {
    return;
  }
  winW.SetVisible(true);
  winW.SetOpacity(1.0);
  winW.SetScale(oneScale);
  let winComp: wref<inkCompoundWidget> = winW as inkCompoundWidget;
  if !IsDefined(winComp) {
    return;
  }
  let spacer: wref<inkWidget> = winComp.GetWidgetByPathName(n"verticalSpacer");
  if IsDefined(spacer) {
    let spacerSize: Vector2;
    spacerSize.X = 100.0;
    spacerSize.Y = 1440.0;
    spacer.SetSize(spacerSize);
  }
  let layoutIdx: wref<inkWidget> = winComp.GetWidgetByPathName(n"windowLayout/windowLayoutIndex");
  if IsDefined(layoutIdx) {
    layoutIdx.SetVisible(true);
    layoutIdx.SetOpacity(1.0);
    layoutIdx.SetScale(oneScale);
    let idxComp: wref<inkCompoundWidget> = layoutIdx as inkCompoundWidget;
    if IsDefined(idxComp) && idxComp.GetNumChildren() > 0 {
      let flashCover: wref<inkWidget> = idxComp.GetWidgetByIndex(0);
      if IsDefined(flashCover) && flashCover.GetOpacity() > 0.5 {
        flashCover.SetOpacity(0.0);
      }
      if idxComp.GetNumChildren() > 1 {
        let bgRect: wref<inkWidget> = idxComp.GetWidgetByIndex(1);
        if IsDefined(bgRect) {
          bgRect.SetScale(oneScale);
        }
      }
    }
  }
}

@addMethod(ComputerMainLayoutWidgetController)
public func GetEr2076LayoutDebugState() -> String {
  let panelVis: Bool = IsDefined(this.m_er2076Panel) && this.m_er2076Panel.IsVisible();
  let winWidget: wref<inkWidget> = this.GetWindowContainer();
  let winVis: Bool = IsDefined(winWidget) && winWidget.IsVisible();
  let container: ref<inkCompoundWidget> = inkWidgetRef.Get(this.m_menuContainer) as inkCompoundWidget;
  let containerChildren: Int32 = IsDefined(container) ? container.GetNumChildren() : -1;
  let panelIdx: Int32 = -1;
  if IsDefined(container) && IsDefined(this.m_er2076Panel) {
    let i: Int32 = 0;
    while i < containerChildren {
      if container.GetWidgetByIndex(i) == this.m_er2076Panel {
        panelIdx = i;
        break;
      }
      i += 1;
    }
  }
  let pSizeStr: String = "0x0";
  if IsDefined(this.m_er2076Panel) {
    let ps: Vector2 = this.m_er2076Panel.GetSize();
    pSizeStr = s"\(Cast<Int32>(ps.X))x\(Cast<Int32>(ps.Y))";
  }
  let ancStr: String = "";
  let cur: wref<inkWidget> = this.m_er2076Panel;
  let depth: Int32 = 0;
  while IsDefined(cur) && depth < 5 {
    let sc: Vector2 = cur.GetScale();
    let vFlag: Int32 = cur.IsVisible() ? 1 : 0;
    let opPct: Int32 = Cast<Int32>(cur.GetOpacity() * 100.0);
    let sxPct: Int32 = Cast<Int32>(sc.X * 100.0);
    let syPct: Int32 = Cast<Int32>(sc.Y * 100.0);
    let nodeToken: String = s"\(NameToString(cur.GetName()))(\(vFlag),\(opPct),\(sxPct)x\(syPct))";
    if NotEquals(ancStr, "") {
      ancStr = s"\(ancStr)>\(nodeToken)";
    } else {
      ancStr = nodeToken;
    }
    cur = cur.GetParentWidget();
    depth += 1;
  }
  return s"panelVis=\(panelVis) winVis=\(winVis) winOpen=\(this.m_isWindowOpened) winID=\(this.m_activeWindowID) pending=\(this.m_er2076PendingOpen) panelIdx=\(panelIdx) containerChildren=\(containerChildren) panelSize=\(pSizeStr) anc=\(ancStr)";
}

@addMethod(ComputerMainLayoutWidgetController)
public func ShowEr2076Config(ownerCtrl: ref<ComputerInkGameController>) -> Void {
  if !IsDefined(ownerCtrl) {
    return;
  }
  this.m_er2076OwnerController = ownerCtrl;

  // Hide all vanilla computer menus cleanly.
  let fileMenu: ref<ComputerMenuWidgetController> = this.GetFileMenuController();
  if IsDefined(fileMenu) { fileMenu.HideFileThumbnailWidgets(); }
  let mailMenu: ref<ComputerMenuWidgetController> = this.GetMailMenuController();
  if IsDefined(mailMenu) { mailMenu.HideFileThumbnailWidgets(); }
  let newsMenu: ref<NewsFeedMenuWidgetController> = this.GetNewsFeedController();
  if IsDefined(newsMenu) { newsMenu.HideBannerWidgets(); }
  this.HideFullBanner();
  if IsDefined(this.m_mailsMenu) { this.m_mailsMenu.SetVisible(false); }
  if IsDefined(this.m_filesMenu) { this.m_filesMenu.SetVisible(false); }
  if IsDefined(this.m_devicesMenu) { this.m_devicesMenu.SetVisible(false); }
  if IsDefined(this.m_newsFeedMenu) { this.m_newsFeedMenu.SetVisible(false); }
  if IsDefined(this.m_mainMenu) { this.m_mainMenu.SetVisible(false); }
  if IsDefined(this.m_internetData) { this.m_internetData.SetVisible(false); }

  let headerTitle: String = "ER2076 SECURITY OVERRIDE";
  if IsDefined(this.m_windowAnimProxy) {
    this.m_windowAnimProxy.UnregisterFromCallback(inkanimEventType.OnFinish, this, n"OnWindowClosed");
    this.m_windowAnimProxy.UnregisterFromCallback(inkanimEventType.OnFinish, this, n"OnWindowOpened");
    this.m_windowAnimProxy.GotoEndAndStop();
    this.m_windowAnimProxy = null;
  }
  this.m_menuToOpen = EComputerMenuType.INVALID;
  this.m_er2076PendingOpen = false;

  if !this.m_isWindowOpened {
    this.ShowWindow(headerTitle, EComputerMenuType.INVALID);
  } else {
    this.m_activeWindowID = headerTitle;
    this.m_isWindowOpened = true;
    this.EnsureEr2076WindowExpanded();
    let winHdr: wref<inkText> = this.GetWindowHeader();
    if IsDefined(winHdr) {
      winHdr.SetText(headerTitle);
    }
  }
  this.MarkManuButtonAsSelected("er2076_config");

  let container: ref<inkCompoundWidget> = inkWidgetRef.Get(this.m_menuContainer) as inkCompoundWidget;
  if !IsDefined(this.m_er2076Panel) && IsDefined(container) {
    this.m_er2076Panel = ownerCtrl.BuildEdgerunnersConfigPanel(container);
  }
  if IsDefined(this.m_er2076Panel) {
    if IsDefined(container) {
      container.ReorderChild(this.m_er2076Panel, 0);
    }
    this.m_er2076Panel.SetVisible(true);
  }
  ownerCtrl.RefreshEdgerunnersConfigUI();
}

@wrapMethod(ComputerMainLayoutWidgetController)
private func ResolveWindowClose() -> Void {
  if this.m_er2076PendingOpen {
    this.m_er2076PendingOpen = false;
    let ownerCtrl: ref<ComputerInkGameController> = this.m_er2076OwnerController;
    if IsDefined(ownerCtrl) {
      this.ShowEr2076Config(ownerCtrl);
      return;
    }
  }
  wrappedMethod();
}

@wrapMethod(ComputerMainLayoutWidgetController)
public func ShowNewsfeed() -> Void {
  this.HideEr2076Config();
  wrappedMethod();
}

@wrapMethod(ComputerMainLayoutWidgetController)
public func ShowMails() -> Void {
  this.HideEr2076Config();
  wrappedMethod();
}

@wrapMethod(ComputerMainLayoutWidgetController)
public func ShowFiles() -> Void {
  this.HideEr2076Config();
  wrappedMethod();
}

@wrapMethod(ComputerMainLayoutWidgetController)
public func ShowDevices() -> Void {
  this.HideEr2076Config();
  wrappedMethod();
}

@wrapMethod(ComputerMainLayoutWidgetController)
public func ShowMainMenu() -> Void {
  this.HideEr2076Config();
  wrappedMethod();
}

@wrapMethod(ComputerMainLayoutWidgetController)
public func ShowInternet(const startingPage: script_ref<String>) -> Void {
  this.HideEr2076Config();
  wrappedMethod(startingPage);
}

@wrapMethod(ComputerMainLayoutWidgetController)
public func HideWindow() -> Void {
  // Safeguard A: only hide the panel widget here; do NOT clear m_er2076PendingOpen
  // so animated switches from another open window still resolve cleanly in ResolveWindowClose().
  if IsDefined(this.m_er2076Panel) {
    this.m_er2076Panel.SetVisible(false);
  }
  wrappedMethod();
}

// -----------------------------------------------------------------------------
// 3. ComputerInkGameController — Panel Builder, Hit Targets & Lifecycle Wraps
// -----------------------------------------------------------------------------

@addField(ComputerInkGameController)
private let m_er2076ModeLabel: wref<inkText>;

@addField(ComputerInkGameController)
private let m_er2076Frame: wref<inkFlex>;

@addField(ComputerInkGameController)
private let m_er2076HitTargets: array<wref<inkRectangle>>;

@addField(ComputerInkGameController)
private let m_er2076BtnBorders: array<wref<inkRectangle>>;

@addField(ComputerInkGameController)
private let m_er2076BtnLabels: array<wref<inkText>>;

@addMethod(ComputerInkGameController)
private func Er2076MakeColor(r: Float, g: Float, b: Float, a: Float) -> HDRColor {
  let c: HDRColor;
  c.Red = r;
  c.Green = g;
  c.Blue = b;
  c.Alpha = a;
  return c;
}

@addMethod(ComputerInkGameController)
private func Er2076MakeMargin(l: Float, t: Float, r: Float, b: Float) -> inkMargin {
  let m: inkMargin;
  m.left = l;
  m.top = t;
  m.right = r;
  m.bottom = b;
  return m;
}

@addMethod(ComputerInkGameController)
private func Er2076MakeVec2(x: Float, y: Float) -> Vector2 {
  let v: Vector2;
  v.X = x;
  v.Y = y;
  return v;
}

@addMethod(ComputerInkGameController)
private func Er2076ResolveGameInstance(out gi: GameInstance) -> Bool {
  let owner: ref<GameObject> = this.GetOwner();
  if !IsDefined(owner) {
    return false;
  }
  gi = owner.GetGame();
  return GameInstance.IsValid(gi);
}

@addMethod(ComputerInkGameController)
private func Er2076CreateText(parent: ref<inkCompoundWidget>, text: String, fontSize: Int32, style: CName, color: HDRColor, uppercase: Bool) -> ref<inkText> {
  let t: ref<inkText> = new inkText();
  t.SetFontFamily("base\\gameplay\\gui\\fonts\\blender\\blender.inkfontfamily", style);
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

@addMethod(ComputerInkGameController)
private func CleanupEr2076ButtonCallbacks() -> Void {
  let i: Int32 = 0;
  while i < ArraySize(this.m_er2076HitTargets) {
    let hitRect: wref<inkRectangle> = this.m_er2076HitTargets[i];
    if IsDefined(hitRect) {
      hitRect.UnregisterFromCallback(n"OnRelease", this, n"OnEr2076TerminalButtonRelease");
      hitRect.UnregisterFromCallback(n"OnHoverOver", this, n"OnEr2076TerminalButtonHoverOver");
      hitRect.UnregisterFromCallback(n"OnHoverOut", this, n"OnEr2076TerminalButtonHoverOut");
    }
    i += 1;
  }
  ArrayClear(this.m_er2076HitTargets);
  ArrayClear(this.m_er2076BtnBorders);
  ArrayClear(this.m_er2076BtnLabels);
  this.m_er2076ModeLabel = null;
  this.m_er2076Frame = null;
}

@addMethod(ComputerInkGameController)
private func Er2076CreatePillButton(parent: ref<inkCompoundWidget>, btnName: CName, labelText: String, width: Float, height: Float) -> ref<inkFlex> {
  let pill: ref<inkFlex> = new inkFlex();
  pill.SetFitToContent(false);
  pill.SetSize(this.Er2076MakeVec2(width, height));
  pill.SetInteractive(false);
  pill.Reparent(parent);

  let border: ref<inkRectangle> = new inkRectangle();
  border.SetHAlign(inkEHorizontalAlign.Fill);
  border.SetVAlign(inkEVerticalAlign.Fill);
  border.SetSize(this.Er2076MakeVec2(width, height));
  border.SetTintColor(this.Er2076MakeColor(0.18, 0.85, 0.92, 0.95));
  border.SetInteractive(false);
  border.Reparent(pill);

  // Rendered inkRectangle is the interactive hit target (mouse + gamepad virtual cursor).
  let hitBg: ref<inkRectangle> = new inkRectangle();
  hitBg.SetName(btnName);
  hitBg.SetHAlign(inkEHorizontalAlign.Fill);
  hitBg.SetVAlign(inkEVerticalAlign.Fill);
  hitBg.SetMargin(this.Er2076MakeMargin(3.0, 3.0, 3.0, 3.0));
  hitBg.SetSize(this.Er2076MakeVec2(width - 6.0, height - 6.0));
  hitBg.SetTintColor(this.Er2076MakeColor(0.04, 0.14, 0.17, 0.96));
  hitBg.SetInteractive(true);
  hitBg.Reparent(pill);

  let lbl: ref<inkText> = this.Er2076CreateText(pill, labelText, 38, n"Bold", this.Er2076MakeColor(0.86, 0.99, 1.0, 1.0), true);
  lbl.SetHAlign(inkEHorizontalAlign.Center);
  lbl.SetVAlign(inkEVerticalAlign.Center);

  hitBg.RegisterToCallback(n"OnRelease", this, n"OnEr2076TerminalButtonRelease");
  hitBg.RegisterToCallback(n"OnHoverOver", this, n"OnEr2076TerminalButtonHoverOver");
  hitBg.RegisterToCallback(n"OnHoverOut", this, n"OnEr2076TerminalButtonHoverOut");

  ArrayPush(this.m_er2076HitTargets, hitBg);
  ArrayPush(this.m_er2076BtnBorders, border);
  ArrayPush(this.m_er2076BtnLabels, lbl);
  return pill;
}

@addMethod(ComputerInkGameController)
private func Er2076CreateToggleRow(parent: ref<inkCompoundWidget>, rowIndex: Int32, title: String, subtitle: String, btnName: CName) -> Void {
  let row: ref<inkFlex> = new inkFlex();
  row.SetHAlign(inkEHorizontalAlign.Fill);
  row.SetVAlign(inkEVerticalAlign.Top);
  row.SetFitToContent(false);
  row.SetSize(this.Er2076MakeVec2(2640.0, 164.0));
  row.SetMargin(this.Er2076MakeMargin(0.0, 0.0, 0.0, 18.0));
  row.SetInteractive(false);
  row.Reparent(parent);

  let rowBorder: ref<inkRectangle> = new inkRectangle();
  rowBorder.SetHAlign(inkEHorizontalAlign.Fill);
  rowBorder.SetVAlign(inkEVerticalAlign.Fill);
  rowBorder.SetSize(this.Er2076MakeVec2(2640.0, 164.0));
  rowBorder.SetTintColor(this.Er2076MakeColor(0.11, 0.42, 0.48, 0.78));
  rowBorder.SetInteractive(false);
  rowBorder.Reparent(row);

  let rowBg: ref<inkRectangle> = new inkRectangle();
  rowBg.SetHAlign(inkEHorizontalAlign.Fill);
  rowBg.SetVAlign(inkEVerticalAlign.Fill);
  rowBg.SetMargin(this.Er2076MakeMargin(2.0, 2.0, 2.0, 2.0));
  rowBg.SetSize(this.Er2076MakeVec2(2636.0, 160.0));
  rowBg.SetTintColor(this.Er2076MakeColor(0.03, 0.065, 0.08, 0.96));
  rowBg.SetInteractive(false);
  rowBg.Reparent(row);

  let accent: ref<inkRectangle> = new inkRectangle();
  accent.SetHAlign(inkEHorizontalAlign.Left);
  accent.SetVAlign(inkEVerticalAlign.Fill);
  accent.SetMargin(this.Er2076MakeMargin(2.0, 2.0, 0.0, 2.0));
  accent.SetSize(this.Er2076MakeVec2(12.0, 160.0));
  accent.SetTintColor(this.Er2076MakeColor(0.16, 0.80, 0.88, 0.95));
  accent.SetInteractive(false);
  accent.Reparent(row);

  let textCol: ref<inkVerticalPanel> = new inkVerticalPanel();
  textCol.SetHAlign(inkEHorizontalAlign.Left);
  textCol.SetVAlign(inkEVerticalAlign.Center);
  textCol.SetMargin(this.Er2076MakeMargin(44.0, 0.0, 0.0, 0.0));
  textCol.SetFitToContent(true);
  textCol.SetInteractive(false);
  textCol.Reparent(row);

  let idxLabel: String = s"0\(rowIndex + 1) // \(title)";
  this.Er2076CreateText(textCol, idxLabel, 42, n"Bold", this.Er2076MakeColor(0.88, 0.98, 1.0, 1.0), true);
  let sub: ref<inkText> = this.Er2076CreateText(textCol, subtitle, 30, n"Medium", this.Er2076MakeColor(0.56, 0.78, 0.84, 0.92), false);
  sub.SetMargin(this.Er2076MakeMargin(0.0, 8.0, 0.0, 0.0));
  sub.SetWrapping(true, 1980.0);

  let pill: ref<inkFlex> = this.Er2076CreatePillButton(row, btnName, "[ ACTIVE ]", 400.0, 88.0);
  pill.SetHAlign(inkEHorizontalAlign.Right);
  pill.SetVAlign(inkEVerticalAlign.Center);
  pill.SetMargin(this.Er2076MakeMargin(0.0, 0.0, 36.0, 0.0));
}

@addMethod(ComputerInkGameController)
public func BuildEdgerunnersConfigPanel(container: ref<inkCompoundWidget>) -> ref<inkFlex> {
  this.CleanupEr2076ButtonCallbacks();

  // Mount at index 0 because vanilla indexFrame (m_menuContainer) uses childOrder=Backward (index 0 = foreground).
  let root: ref<inkFlex> = new inkFlex();
  root.SetName(n"er2076_config_panel");
  root.SetAnchor(inkEAnchor.Fill);
  root.SetHAlign(inkEHorizontalAlign.Fill);
  root.SetVAlign(inkEVerticalAlign.Fill);
  root.SetFitToContent(false);
  root.SetSize(this.Er2076MakeVec2(3211.0, 1440.0));
  root.SetInteractive(false);
  root.Reparent(container, 0);

  let backdrop: ref<inkRectangle> = new inkRectangle();
  backdrop.SetHAlign(inkEHorizontalAlign.Fill);
  backdrop.SetVAlign(inkEVerticalAlign.Fill);
  backdrop.SetSize(this.Er2076MakeVec2(3211.0, 1440.0));
  backdrop.SetTintColor(this.Er2076MakeColor(0.02, 0.04, 0.05, 0.99));
  backdrop.SetInteractive(false);
  backdrop.Reparent(root);

  // Centered 2760x1240 terminal frame (~86% of 3211x1440 monitor, safe for both 16:9 and 21:9).
  let frame: ref<inkFlex> = new inkFlex();
  frame.SetHAlign(inkEHorizontalAlign.Center);
  frame.SetVAlign(inkEVerticalAlign.Center);
  frame.SetFitToContent(false);
  frame.SetSize(this.Er2076MakeVec2(2760.0, 1240.0));
  frame.SetInteractive(false);
  frame.Reparent(root);
  this.m_er2076Frame = frame;

  let outerBorder: ref<inkRectangle> = new inkRectangle();
  outerBorder.SetHAlign(inkEHorizontalAlign.Fill);
  outerBorder.SetVAlign(inkEVerticalAlign.Fill);
  outerBorder.SetSize(this.Er2076MakeVec2(2760.0, 1240.0));
  outerBorder.SetTintColor(this.Er2076MakeColor(0.18, 0.86, 0.94, 0.95));
  outerBorder.SetInteractive(false);
  outerBorder.Reparent(frame);

  let innerBg: ref<inkRectangle> = new inkRectangle();
  innerBg.SetHAlign(inkEHorizontalAlign.Fill);
  innerBg.SetVAlign(inkEVerticalAlign.Fill);
  innerBg.SetMargin(this.Er2076MakeMargin(4.0, 4.0, 4.0, 4.0));
  innerBg.SetSize(this.Er2076MakeVec2(2752.0, 1232.0));
  innerBg.SetTintColor(this.Er2076MakeColor(0.025, 0.055, 0.068, 0.99));
  innerBg.SetInteractive(false);
  innerBg.Reparent(frame);

  let body: ref<inkVerticalPanel> = new inkVerticalPanel();
  body.SetHAlign(inkEHorizontalAlign.Center);
  body.SetVAlign(inkEVerticalAlign.Top);
  body.SetMargin(this.Er2076MakeMargin(0.0, 32.0, 0.0, 0.0));
  body.SetFitToContent(true);
  body.SetInteractive(false);
  body.Reparent(frame);

  // --- Header Bar ---
  let header: ref<inkFlex> = new inkFlex();
  header.SetHAlign(inkEHorizontalAlign.Fill);
  header.SetVAlign(inkEVerticalAlign.Top);
  header.SetFitToContent(false);
  header.SetSize(this.Er2076MakeVec2(2640.0, 112.0));
  header.SetMargin(this.Er2076MakeMargin(0.0, 0.0, 0.0, 22.0));
  header.SetInteractive(false);
  header.Reparent(body);

  let headerBg: ref<inkRectangle> = new inkRectangle();
  headerBg.SetHAlign(inkEHorizontalAlign.Fill);
  headerBg.SetVAlign(inkEVerticalAlign.Fill);
  headerBg.SetSize(this.Er2076MakeVec2(2640.0, 112.0));
  headerBg.SetTintColor(this.Er2076MakeColor(0.05, 0.16, 0.20, 0.95));
  headerBg.SetInteractive(false);
  headerBg.Reparent(header);

  let headerTitle: ref<inkText> = this.Er2076CreateText(
    header,
    "SYS://EDGERUNNERS_2076  //  SECURITY OVERRIDE TERMINAL",
    52,
    n"Bold",
    this.Er2076MakeColor(0.45, 0.98, 1.0, 1.0),
    true
  );
  headerTitle.SetHAlign(inkEHorizontalAlign.Left);
  headerTitle.SetVAlign(inkEVerticalAlign.Center);
  headerTitle.SetMargin(this.Er2076MakeMargin(36.0, 0.0, 0.0, 0.0));

  // --- Master Preset Bar ---
  let presetBar: ref<inkFlex> = new inkFlex();
  presetBar.SetHAlign(inkEHorizontalAlign.Fill);
  presetBar.SetVAlign(inkEVerticalAlign.Top);
  presetBar.SetFitToContent(false);
  presetBar.SetSize(this.Er2076MakeVec2(2640.0, 138.0));
  presetBar.SetMargin(this.Er2076MakeMargin(0.0, 0.0, 0.0, 24.0));
  presetBar.SetInteractive(false);
  presetBar.Reparent(body);

  let presetBorder: ref<inkRectangle> = new inkRectangle();
  presetBorder.SetHAlign(inkEHorizontalAlign.Fill);
  presetBorder.SetVAlign(inkEVerticalAlign.Fill);
  presetBorder.SetSize(this.Er2076MakeVec2(2640.0, 138.0));
  presetBorder.SetTintColor(this.Er2076MakeColor(0.14, 0.62, 0.70, 0.85));
  presetBorder.SetInteractive(false);
  presetBorder.Reparent(presetBar);

  let presetBg: ref<inkRectangle> = new inkRectangle();
  presetBg.SetHAlign(inkEHorizontalAlign.Fill);
  presetBg.SetVAlign(inkEVerticalAlign.Fill);
  presetBg.SetMargin(this.Er2076MakeMargin(2.0, 2.0, 2.0, 2.0));
  presetBg.SetSize(this.Er2076MakeVec2(2636.0, 134.0));
  presetBg.SetTintColor(this.Er2076MakeColor(0.035, 0.09, 0.11, 0.96));
  presetBg.SetInteractive(false);
  presetBg.Reparent(presetBar);

  let modeCol: ref<inkVerticalPanel> = new inkVerticalPanel();
  modeCol.SetHAlign(inkEHorizontalAlign.Left);
  modeCol.SetVAlign(inkEVerticalAlign.Center);
  modeCol.SetMargin(this.Er2076MakeMargin(36.0, 0.0, 0.0, 0.0));
  modeCol.SetFitToContent(true);
  modeCol.SetInteractive(false);
  modeCol.Reparent(presetBar);

  this.Er2076CreateText(modeCol, "MASTER DIFFICULTY PROFILE", 28, n"Medium", this.Er2076MakeColor(0.55, 0.80, 0.85, 0.90), true);
  this.m_er2076ModeLabel = this.Er2076CreateText(modeCol, "MODE: MASOCHIST", 46, n"Bold", this.Er2076MakeColor(0.96, 0.36, 0.36, 1.0), true);

  let presetBtns: ref<inkHorizontalPanel> = new inkHorizontalPanel();
  presetBtns.SetHAlign(inkEHorizontalAlign.Right);
  presetBtns.SetVAlign(inkEVerticalAlign.Center);
  presetBtns.SetMargin(this.Er2076MakeMargin(0.0, 0.0, 36.0, 0.0));
  presetBtns.SetFitToContent(true);
  presetBtns.SetInteractive(false);
  presetBtns.Reparent(presetBar);

  let masoBtn: ref<inkFlex> = this.Er2076CreatePillButton(presetBtns, n"er2076_btn_preset_masochist", "[ MASOCHIST ]", 420.0, 84.0);
  masoBtn.SetMargin(this.Er2076MakeMargin(0.0, 0.0, 24.0, 0.0));
  this.Er2076CreatePillButton(presetBtns, n"er2076_btn_preset_casual", "[ FILTHY CASUAL ]", 470.0, 84.0);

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
    "APARTMENT MAXTAC RAIDS (EXCEPT OZOB)",
    "High-cyberpsycho partner apartment MaxTac raids (Ozob's raid always stays active).",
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
  let footer: ref<inkFlex> = new inkFlex();
  footer.SetHAlign(inkEHorizontalAlign.Fill);
  footer.SetVAlign(inkEVerticalAlign.Top);
  footer.SetFitToContent(false);
  footer.SetSize(this.Er2076MakeVec2(2640.0, 116.0));
  footer.SetMargin(this.Er2076MakeMargin(0.0, 10.0, 0.0, 0.0));
  footer.SetInteractive(false);
  footer.Reparent(body);

  let footerBg: ref<inkRectangle> = new inkRectangle();
  footerBg.SetHAlign(inkEHorizontalAlign.Fill);
  footerBg.SetVAlign(inkEVerticalAlign.Fill);
  footerBg.SetSize(this.Er2076MakeVec2(2640.0, 116.0));
  footerBg.SetTintColor(this.Er2076MakeColor(0.02, 0.05, 0.06, 0.90));
  footerBg.SetInteractive(false);
  footerBg.Reparent(footer);

  let footerText: ref<inkText> = this.Er2076CreateText(
    footer,
    "NOTE: Killed bodies do not stand up in place - leave/revisit area or reload for vendors/Ozob (romances respawn via spawners). Already-Failed quests stay Failed; pre-update deaths lack romance snapshots.",
    28,
    n"Medium",
    this.Er2076MakeColor(0.60, 0.76, 0.80, 0.88),
    false
  );
  footerText.SetHAlign(inkEHorizontalAlign.Left);
  footerText.SetVAlign(inkEVerticalAlign.Center);
  footerText.SetMargin(this.Er2076MakeMargin(28.0, 0.0, 28.0, 0.0));
  footerText.SetWrapping(true, 2580.0);

  return root;
}

@addMethod(ComputerInkGameController)
private func Er2076FindButtonIndex(btnName: CName) -> Int32 {
  let i: Int32 = 0;
  while i < ArraySize(this.m_er2076HitTargets) {
    let b: wref<inkRectangle> = this.m_er2076HitTargets[i];
    if IsDefined(b) && Equals(b.GetName(), btnName) {
      return i;
    }
    i += 1;
  }
  return -1;
}

@addMethod(ComputerInkGameController)
private func Er2076StyleButton(idx: Int32, borderCol: HDRColor, bgCol: HDRColor, textCol: HDRColor, label: String) -> Void {
  if idx < 0 || idx >= ArraySize(this.m_er2076HitTargets) {
    return;
  }
  let bg: wref<inkRectangle> = this.m_er2076HitTargets[idx];
  let border: wref<inkRectangle> = this.m_er2076BtnBorders[idx];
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

@addMethod(ComputerInkGameController)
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

@addMethod(ComputerInkGameController)
public func RefreshEdgerunnersConfigUI() -> Void {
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
  while i < ArraySize(this.m_er2076HitTargets) {
    let b: wref<inkRectangle> = this.m_er2076HitTargets[i];
    if IsDefined(b) {
      this.Er2076RefreshSingleButton(b.GetName(), false);
    }
    i += 1;
  }
}

@addMethod(ComputerInkGameController)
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

@addMethod(ComputerInkGameController)
protected cb func OnEr2076TerminalButtonRelease(evt: ref<inkPointerEvent>) -> Bool {
  if !IsDefined(evt) || this.IsInteractivityBlocked() {
    return false;
  }
  if !evt.IsAction(n"click") && !evt.IsAction(n"click_devices") && !evt.IsAction(n"tap") {
    return false;
  }
  let target: wref<inkWidget> = evt.GetCurrentTarget();
  if !IsDefined(target) {
    return false;
  }
  evt.Handle();
  this.PlaySound(n"Button", n"OnPress");

  let gi: GameInstance;
  if !this.Er2076ResolveGameInstance(gi) {
    return true;
  }
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  if !IsDefined(qs) {
    return true;
  }

  let btnName: CName = target.GetName();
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

@addMethod(ComputerInkGameController)
protected cb func OnEr2076TerminalButtonHoverOver(evt: ref<inkPointerEvent>) -> Bool {
  if !IsDefined(evt) || this.IsInteractivityBlocked() {
    return false;
  }
  let target: wref<inkWidget> = evt.GetCurrentTarget();
  if IsDefined(target) {
    this.PlaySound(n"Button", n"OnHoverOver");
    this.Er2076RefreshSingleButton(target.GetName(), true);
  }
  return true;
}

@addMethod(ComputerInkGameController)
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

@wrapMethod(ComputerInkGameController)
private func ShowMenuByName(elementName: String) -> Void {
  if Equals(elementName, "er2076_config") {
    let layout: ref<ComputerMainLayoutWidgetController> = this.GetMainLayoutController();
    if IsDefined(layout) {
      layout.ShowEr2076Config(this);
    }
    return;
  }
  wrappedMethod(elementName);
}

@wrapMethod(ComputerInkGameController)
private func HideMenuByName(elementName: String) -> Void {
  if Equals(elementName, "er2076_config") {
    let layout: ref<ComputerMainLayoutWidgetController> = this.GetMainLayoutController();
    if IsDefined(layout) {
      layout.HideEr2076Config();
    }
    return;
  }
  wrappedMethod(elementName);
}

@wrapMethod(ComputerInkGameController)
protected func TurnOff() -> Void {
  this.CleanupEr2076ButtonCallbacks();
  let layout: ref<ComputerMainLayoutWidgetController> = this.GetMainLayoutController();
  if IsDefined(layout) {
    layout.CleanupEr2076Panel();
  }
  wrappedMethod();
}

@addMethod(ComputerInkGameController)
public func WakeAndShowMails() -> Void {
  let layout: ref<ComputerMainLayoutWidgetController> = this.GetMainLayoutController();
  if !IsDefined(layout) {
    return;
  }
  layout.HideScreenSaver();
  layout.ShowWallpaper();
  this.RequestMenuButtonWidgetsUpdate();
  this.GoToMenu("mails");
}

@addMethod(ComputerInkGameController)
public func ClickEr2076ConfigTab() -> Void {
  this.GoToMenu("er2076_config");
}

@addMethod(ComputerInkGameController)
public func OpenEr2076ConfigTab(switchFromMails: Bool) -> Void {
  let layout: ref<ComputerMainLayoutWidgetController> = this.GetMainLayoutController();
  if !IsDefined(layout) {
    return;
  }
  layout.HideScreenSaver();
  layout.ShowWallpaper();
  this.RequestMenuButtonWidgetsUpdate();
  if switchFromMails {
    layout.ShowMails();
    return;
  }
  layout.ShowEr2076Config(this);
}

@addMethod(ComputerInkGameController)
public func GetEr2076UiDebugState() -> String {
  let layout: ref<ComputerMainLayoutWidgetController> = this.GetMainLayoutController();
  let layoutDbg: String = IsDefined(layout)
    ? layout.GetEr2076LayoutDebugState()
    : "panelVis=false winVis=false winOpen=false winID= pending=false panelIdx=-1 containerChildren=-1 panelSize=0x0";
  let frameSizeStr: String = "0x0";
  if IsDefined(this.m_er2076Frame) {
    let fs: Vector2 = this.m_er2076Frame.GetSize();
    frameSizeStr = s"\(Cast<Int32>(fs.X))x\(Cast<Int32>(fs.Y))";
  }
  let hit0SizeStr: String = "0x0";
  let hitCount: Int32 = ArraySize(this.m_er2076HitTargets);
  if hitCount > 0 && IsDefined(this.m_er2076HitTargets[0]) {
    let hs: Vector2 = this.m_er2076HitTargets[0].GetSize();
    hit0SizeStr = s"\(Cast<Int32>(hs.X))x\(Cast<Int32>(hs.Y))";
  }
  let modeText: String = IsDefined(this.m_er2076ModeLabel) ? this.m_er2076ModeLabel.GetText() : "";
  let names: String = "";
  let i: Int32 = 0;
  while i < hitCount {
    let hitRect: wref<inkRectangle> = this.m_er2076HitTargets[i];
    if IsDefined(hitRect) {
      if NotEquals(names, "") {
        names = s"\(names),";
      }
      names = s"\(names)\(NameToString(hitRect.GetName()))";
    }
    i += 1;
  }
  return s"\(layoutDbg) frameSize=\(frameSizeStr) hit0Size=\(hit0SizeStr) hitCount=\(hitCount) mode=\(modeText) hits=\(names)";
}

@wrapMethod(ComputerInkGameController)
protected cb func OnUninitialize() -> Bool {
  this.CleanupEr2076ButtonCallbacks();
  let layout: ref<ComputerMainLayoutWidgetController> = this.GetMainLayoutController();
  if IsDefined(layout) {
    layout.CleanupEr2076Panel();
  }
  return wrappedMethod();
}
