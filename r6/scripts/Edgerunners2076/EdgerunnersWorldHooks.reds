module Edgerunners2076

// =============================================================================
// Active-Mission Phone Call Suppression & Save Lock Hooks (Pure 2.51 REDscript)
// =============================================================================

@wrapMethod(PhoneSystem)
private func OnTriggerCall(request: ref<questTriggerCallRequest>) -> Void {
  if EdgerunnersEncounterSystem.ShouldBlockIncomingPhoneCall(request) {
    return;
  }
  wrappedMethod(request);
}

@wrapMethod(NewHudPhoneGameController)
protected cb func OnPhoneCall(value: Variant) -> Bool {
  let callInfo: PhoneCallInformation = FromVariant<PhoneCallInformation>(value);
  if Equals(callInfo.callPhase, questPhoneCallPhase.EndCall) {
    return wrappedMethod(value);
  }
  if Equals(callInfo.callPhase, questPhoneCallPhase.IncomingCall) && !callInfo.isPlayerCalling {
    if EdgerunnersStateSystem.IsDeadRomanceContactId(GetGameInstance(), NameToString(callInfo.contactName)) {
      return false;
    }
  }
  return wrappedMethod(value);
}

@wrapMethod(NewHudPhoneGameController)
protected cb func OnJournalUpdate(hash: Uint32, className: CName, notifyOption: JournalNotifyOption, changeType: JournalChangeType) -> Bool {
  if (Equals(className, n"gameJournalPhoneMessage") || Equals(className, n"gameJournalPhoneChoiceEntry"))
    && IsDefined(this.m_journalMgr) {
    let entry: wref<JournalEntry> = this.m_journalMgr.GetEntry(hash);
    if IsDefined(entry) {
      let cur: wref<JournalEntry> = entry;
      let contact: wref<JournalContact> = null;
      let hops: Int32 = 0;
      while IsDefined(cur) && hops < 4 {
        contact = cur as JournalContact;
        if IsDefined(contact) {
          break;
        }
        cur = this.m_journalMgr.GetParentEntry(cur);
        hops += 1;
      }
      if IsDefined(contact) && EdgerunnersStateSystem.IsDeadRomanceContactId(GetGameInstance(), contact.GetId()) {
        this.m_journalMgr.SetEntryVisited(entry, true);
        if Equals(className, n"gameJournalPhoneMessage")
          && Equals(this.m_journalMgr.GetEntryState(entry), gameJournalEntryState.Active) {
          this.m_journalMgr.ChangeEntryStateByHash(hash, gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
        }
        return false;
      }
    }
  }
  return wrappedMethod(hash, className, notifyOption, changeType);
}

@wrapMethod(NewHudPhoneGameController)
public func PushSMSNotification(msgEntry: wref<JournalPhoneMessage>, opt action: ref<GenericNotificationBaseAction>) -> Void {
  if IsDefined(msgEntry) && IsDefined(this.m_journalMgr) {
    let msgConv: wref<JournalPhoneConversation> = this.m_journalMgr.GetParentEntry(msgEntry) as JournalPhoneConversation;
    let msgContact: wref<JournalContact> = IsDefined(msgConv)
      ? this.m_journalMgr.GetParentEntry(msgConv) as JournalContact
      : null;
    if IsDefined(msgContact) && EdgerunnersStateSystem.IsDeadRomanceContactId(GetGameInstance(), msgContact.GetId()) {
      return;
    }
  }
  wrappedMethod(msgEntry, action);
}

@wrapMethod(MessengerUtils)
private static func AddContactData(journal: ref<JournalManager>, contactDataArray: script_ref<array<ref<IScriptable>>>, contactEntry: ref<JournalContact>, const trackedEntriesHashList: script_ref<array<Int32>>, includeUnknown: Bool, skipEmpty: Bool, includeWithNoUnread: Bool, includeWithNoReplies: Bool, opt activeDataSync: wref<MessengerContactSyncData>) -> Void {
  let startIdx: Int32 = ArraySize(Deref(contactDataArray));
  wrappedMethod(journal, contactDataArray, contactEntry, trackedEntriesHashList, includeUnknown, skipEmpty, includeWithNoUnread, includeWithNoReplies, activeDataSync);
  if IsDefined(contactEntry) && EdgerunnersStateSystem.IsDeadRomanceContactId(GetGameInstance(), contactEntry.GetId()) {
    let idx: Int32 = ArraySize(Deref(contactDataArray)) - 1;
    while idx >= startIdx {
      let cd: ref<ContactData> = Deref(contactDataArray)[idx] as ContactData;
      if IsDefined(cd) {
        ArrayClear(cd.unreadMessages);
        cd.playerCanReply = false;
        cd.hasQuestImportantReply = false;
        cd.questRelated = false;
        cd.isCallable = false;
        cd.repliesCount = 0;
        if Equals(cd.id, "mq055_invite") || Equals(cd.id, "mq055_gift") || !includeWithNoUnread {
          ArrayErase(Deref(contactDataArray), idx);
        }
      }
      idx -= 1;
    }
  }
  // C5 Path 5: substitute {AMOUNT} in Kiwi contact preview text.
  let pIdx: Int32 = startIdx;
  while pIdx < ArraySize(Deref(contactDataArray)) {
    let cdP: ref<ContactData> = Deref(contactDataArray)[pIdx] as ContactData;
    if IsDefined(cdP) {
      if StrContains(cdP.lastMesssagePreview, "{AMOUNT}") || StrContains(GetLocalizedText(cdP.lastMesssagePreview), "{AMOUNT}") {
        cdP.lastMesssagePreview = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(cdP.lastMesssagePreview);
      }
      if StrContains(cdP.localizedPreview, "{AMOUNT}") || StrContains(GetLocalizedText(cdP.localizedPreview), "{AMOUNT}") {
        cdP.localizedPreview = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(cdP.localizedPreview);
      }
    }
    pIdx += 1;
  }
}

// C5 Path 1: MessengerNotification toast popup ({AMOUNT} dynamic Kiwi SMS).
@wrapMethod(MessengerNotification)
public func SetNotificationData(notificationData: ref<GenericNotificationViewData>) -> Void {
  let msgData: ref<PhoneMessageNotificationViewData> = notificationData as PhoneMessageNotificationViewData;
  if IsDefined(msgData) {
    let raw: String = StrLen(msgData.SMSLocKey) > 0 ? msgData.SMSLocKey : msgData.SMSText;
    let formatted: String = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(raw);
    if !Equals(formatted, raw) {
      msgData.SMSLocKey = "";
      msgData.SMSText = formatted;
    }
  }
  wrappedMethod(notificationData);
}

// C5 Path 2: Full-screen Phone/Messages thread bubble ({AMOUNT} dynamic Kiwi SMS).
@wrapMethod(MessangerItemRenderer)
protected func OnJournalEntryUpdated(entry: wref<JournalEntry>, extraData: ref<IScriptable>) -> Void {
  wrappedMethod(entry, extraData);
  let msg: wref<JournalPhoneMessage> = entry as JournalPhoneMessage;
  if IsDefined(msg) {
    let raw: String = msg.GetText();
    let formatted: String = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(raw);
    if !Equals(formatted, GetLocalizedText(raw)) && !Equals(formatted, raw) {
      inkTextRef.SetText(this.m_labelPathRef, formatted);
    }
  }
}

// C5 Path 3: HUD Phone Message popup ({AMOUNT} dynamic Kiwi SMS).
@wrapMethod(HudPhoneMessageController)
protected func OnDequeue(message: wref<JournalPhoneMessage>) -> Void {
  wrappedMethod(message);
  if IsDefined(message) {
    let raw: String = message.GetText();
    let formatted: String = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(raw);
    if !Equals(formatted, GetLocalizedText(raw)) && !Equals(formatted, raw) {
      if StrLen(formatted) > this.m_MessageMaxLength {
        formatted = StrLeft(formatted, this.m_MessageMaxLength - StrLen(this.m_MessageTopper)) + this.m_MessageTopper;
      }
      inkTextRef.SetText(this.m_MessageText, formatted);
    }
  }
}

// C5 Path 4: Legacy PhoneMessageNotificationsGameController widget ({AMOUNT} dynamic Kiwi SMS).
@wrapMethod(PhoneMessageNotificationsGameController)
private func ShowNotification() -> Void {
  wrappedMethod();
  if IsDefined(this.m_data) {
    let entry: wref<JournalPhoneMessage> = this.m_data.journalEntry as JournalPhoneMessage;
    if IsDefined(entry) {
      let raw: String = entry.GetText();
      let formatted: String = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(raw);
      if !Equals(formatted, GetLocalizedText(raw)) && !Equals(formatted, raw) {
        if StrLen(formatted) > this.m_maxMessageSize {
          formatted = StrLeft(formatted, this.m_maxMessageSize) + "...";
        }
        inkTextRef.SetText(this.m_text, formatted);
      }
    }
  }
}

// C5 Path 6: JournalManager.GetContactDataArray HUD dialer preview ({AMOUNT} dynamic Kiwi SMS).
@wrapMethod(JournalManager)
public func GetContactDataArray(includeUnknown: Bool, includeNonCallable: Bool) -> array<ref<IScriptable>> {
  let arr: array<ref<IScriptable>> = wrappedMethod(includeUnknown, includeNonCallable);
  let i: Int32 = 0;
  while i < ArraySize(arr) {
    let cd: ref<ContactData> = arr[i] as ContactData;
    if IsDefined(cd) {
      if StrContains(cd.lastMesssagePreview, "{AMOUNT}") || StrContains(GetLocalizedText(cd.lastMesssagePreview), "{AMOUNT}") {
        cd.lastMesssagePreview = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(cd.lastMesssagePreview);
      }
      if StrContains(cd.localizedPreview, "{AMOUNT}") || StrContains(GetLocalizedText(cd.localizedPreview), "{AMOUNT}") {
        cd.localizedPreview = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(cd.localizedPreview);
      }
    }
    i += 1;
  }
  return arr;
}

// M4 Re-Transmog Guard: blocks re-applying David's jacket visual while Lucy has it (lifted once Lucy drops it).
@wrapMethod(EquipmentSystemPlayerData)
private func EquipVisuals(item: ItemID) -> Void {
  if ItemID.IsValid(item) && ItemID.GetTDBID(item) == t"Items.MQ049_martinez_jacket"
    && IsDefined(this.m_owner)
    && EdgerunnersEncounterSystem.IsDavidJacketTransmogLocked(this.m_owner.GetGame()) {
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.m_owner.GetGame());
    if IsDefined(fb) {
      fb.ShowOnscreenMessage("Lucy has David's jacket.", 2.5);
    }
    return;
  }
  wrappedMethod(item);
}

@wrapMethod(EquipmentSystemPlayerData)
public func EquipWardrobeSet(setID: gameWardrobeClothingSetIndex) -> Void {
  if IsDefined(this.m_owner) && EdgerunnersEncounterSystem.IsDavidJacketTransmogLocked(this.m_owner.GetGame()) {
    let gi: GameInstance = this.m_owner.GetGame();
    let ws: ref<WardrobeSystem> = GameInstance.GetWardrobeSystem(gi);
    if IsDefined(ws) {
      let sets: array<ref<ClothingSet>> = ws.GetClothingSets();
      let s: Int32 = 0;
      while s < ArraySize(sets) {
        let cs: ref<ClothingSet> = sets[s];
        if IsDefined(cs) && Equals(cs.setID, setID) {
          let modified: Bool = false;
          let j: Int32 = 0;
          while j < ArraySize(cs.clothingList) {
            if ItemID.IsValid(cs.clothingList[j].visualItem)
              && ItemID.GetTDBID(cs.clothingList[j].visualItem) == t"Items.MQ049_martinez_jacket" {
              cs.clothingList[j].visualItem = ItemID.None();
              modified = true;
            }
            j += 1;
          }
          if modified {
            ws.PushBackClothingSet(cs);
            let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
            if IsDefined(fb) {
              fb.ShowOnscreenMessage("Lucy has David's jacket.", 2.5);
            }
          }
        }
        s += 1;
      }
    }
  }
  wrappedMethod(setID);
}

// C2 Bump Hook: runs BEFORE wrappedMethod(evt) (which early-returns on AIA_Friendly) so bumping reunion Ozob drops his sandwich.
@wrapMethod(ReactionManagerComponent)
protected cb func OnBumpEvent(evt: ref<BumpEvent>) -> Bool {
  let owner: ref<NPCPuppet> = this.GetOwner() as NPCPuppet;
  if IsDefined(owner) {
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(owner.GetGame());
    if IsDefined(encSys) && encSys.IsReunionOzobPuppet(owner) {
      encSys.OnOzobMotelBumped(owner);
    }
  }
  return wrappedMethod(evt);
}

@wrapMethod(JournalNotificationQueue)
private func PushQuestNotification(questEntry: wref<JournalQuest>, state: gameJournalEntryState) -> Void {
  if IsDefined(questEntry) && Equals(questEntry.GetId(), "mq055_romance_apartment") {
    let gi: GameInstance = GetGameInstance();
    if EdgerunnersStateSystem.IsAnyRomanceDeadStatic(gi)
      && !EdgerunnersStateSystem.IsAnyLivingRomanceActiveInMq055Static(gi) {
      return;
    }
  }
  wrappedMethod(questEntry, state);
}

@wrapMethod(SaveLocksManager)
private func IsSavingLocked() -> Bool {
  if EdgerunnersStateSystem.IsModSavingLocked(this.GetGameInstance()) {
    return true;
  }
  return wrappedMethod();
}

// =============================================================================
// Live Top-Right Vanilla Quest Tracker HUD Override (QuestTrackerGameController)
// Displays live Edgerunners 2076 mission title & objective instead of Nocturne Op55N1.
// Custom inkText attaches to m_questTrackerContainer (never m_ObjectiveContainer) so
// vanilla QuestTrackerObjectiveLogicController casts can never fail.
// =============================================================================

@addField(QuestTrackerObjectiveLogicController)
private let m_edgerunnersTitleCol: ref<inkVerticalPanel>;

@addField(QuestTrackerObjectiveLogicController)
private let m_edgerunnersDavidBarRow: ref<inkHorizontalPanel>;

@addField(QuestTrackerObjectiveLogicController)
private let m_edgerunnersDavidBarFill: ref<inkRectangle>;

@addField(QuestTrackerObjectiveLogicController)
private let m_edgerunnersDavidBarText: ref<inkText>;

@addMethod(QuestTrackerObjectiveLogicController)
public func UpdateEdgerunnersHealthBar(visible: Bool, label: String, hpPct: Int32, secondsLeft: Int32) -> String {
  if !visible {
    if IsDefined(this.m_edgerunnersDavidBarRow) {
      this.m_edgerunnersDavidBarRow.SetVisible(false);
    }
    return "";
  }

  if !IsDefined(this.m_edgerunnersDavidBarRow) {
    let rootComp: ref<inkCompoundWidget> = this.GetRootCompoundWidget();
    let listPanel: ref<inkHorizontalPanel> = IsDefined(rootComp) ? (rootComp.GetWidget(n"list") as inkHorizontalPanel) : null;
    let titleWidget: wref<inkWidget> = inkWidgetRef.Get(this.m_objectiveTitle);
    if !IsDefined(listPanel) || !IsDefined(titleWidget) {
      return "";
    }

    let titleCol: ref<inkVerticalPanel> = new inkVerticalPanel();
    titleCol.SetName(n"EdgerunnersTitleCol");
    titleCol.SetFitToContent(true);
    titleCol.SetChildOrder(inkEChildOrder.Forward);
    titleCol.SetHAlign(inkEHorizontalAlign.Left);
    titleCol.Reparent(listPanel);
    titleWidget.Reparent(titleCol, 0);
    this.m_edgerunnersTitleCol = titleCol;

    let barRow: ref<inkHorizontalPanel> = new inkHorizontalPanel();
    barRow.SetName(n"EdgerunnersDavidBarRow");
    barRow.SetFitToContent(true);
    barRow.SetMargin(0.0, 6.0, 0.0, 0.0);
    barRow.Reparent(titleCol, 1);

    let trackCanvas: ref<inkCanvas> = new inkCanvas();
    trackCanvas.SetName(n"EdgerunnersDavidBarTrack");
    trackCanvas.SetSize(220.0, 12.0);
    trackCanvas.SetVAlign(inkEVerticalAlign.Center);
    trackCanvas.Reparent(barRow);

    let bgRect: ref<inkRectangle> = new inkRectangle();
    bgRect.SetName(n"EdgerunnersDavidBarBg");
    bgRect.SetSize(220.0, 12.0);
    let bgColor: HDRColor;
    bgColor.Red = 0.12; bgColor.Green = 0.12; bgColor.Blue = 0.14; bgColor.Alpha = 0.85;
    bgRect.SetTintColor(bgColor);
    bgRect.Reparent(trackCanvas);

    let fillRect: ref<inkRectangle> = new inkRectangle();
    fillRect.SetName(n"EdgerunnersDavidBarFill");
    fillRect.SetSize(132.0, 12.0);
    fillRect.Reparent(trackCanvas);

    let txt: ref<inkText> = new inkText();
    txt.SetName(n"EdgerunnersDavidBarText");
    txt.SetFontFamily("base\\gameplay\\gui\\fonts\\blender\\blender.inkfontfamily", n"Medium");
    txt.SetFontSize(26);
    txt.SetLetterCase(textLetterCase.OriginalCase);
    txt.SetFitToContent(true);
    txt.SetMargin(10.0, 0.0, 0.0, 0.0);
    txt.SetVAlign(inkEVerticalAlign.Center);
    txt.Reparent(barRow);

    this.m_edgerunnersDavidBarRow = barRow;
    this.m_edgerunnersDavidBarFill = fillRect;
    this.m_edgerunnersDavidBarText = txt;
  }

  let clampedPct: Int32 = Clamp(hpPct, 0, 100);
  let clampedSec: Int32 = Max(0, secondsLeft);
  let mins: Int32 = clampedSec / 60;
  let secs: Int32 = clampedSec % 60;
  let secStr: String = secs < 10 ? s"0\(secs)" : s"\(secs)";
  let ratio: Float = ClampF(Cast<Float>(clampedPct) / 100.0, 0.0, 1.0);

  let fillColor: HDRColor;
  if clampedPct <= 25 {
    fillColor.Red = 1.0; fillColor.Green = 0.22; fillColor.Blue = 0.22; fillColor.Alpha = 1.0;
  } else {
    fillColor.Red = 1.0; fillColor.Green = 0.78; fillColor.Blue = 0.20; fillColor.Alpha = 1.0;
  }

  if IsDefined(this.m_edgerunnersDavidBarFill) {
    this.m_edgerunnersDavidBarFill.SetSize(220.0 * ratio, 12.0);
    this.m_edgerunnersDavidBarFill.SetTintColor(fillColor);
  }
  let renderedText: String = s"\(label): \(clampedPct)% (\(mins):\(secStr))";
  if IsDefined(this.m_edgerunnersDavidBarText) {
    this.m_edgerunnersDavidBarText.SetText(renderedText);
    this.m_edgerunnersDavidBarText.SetTintColor(fillColor);
  }
  if IsDefined(this.m_edgerunnersDavidBarRow) {
    this.m_edgerunnersDavidBarRow.SetVisible(true);
  }
  return renderedText;
}

@addMethod(QuestTrackerObjectiveLogicController)
public func UpdateEdgerunnersTimerBar(visible: Bool, displayText: String, fillRatio: Float, isUrgent: Bool) -> String {
  if !visible {
    if IsDefined(this.m_edgerunnersDavidBarRow) {
      this.m_edgerunnersDavidBarRow.SetVisible(false);
    }
    return "";
  }
  if !IsDefined(this.m_edgerunnersDavidBarRow) {
    let rootComp: ref<inkCompoundWidget> = this.GetRootCompoundWidget();
    let listPanel: ref<inkHorizontalPanel> = IsDefined(rootComp) ? (rootComp.GetWidget(n"list") as inkHorizontalPanel) : null;
    let titleWidget: wref<inkWidget> = inkWidgetRef.Get(this.m_objectiveTitle);
    if !IsDefined(listPanel) || !IsDefined(titleWidget) {
      return "";
    }
    let titleCol: ref<inkVerticalPanel> = new inkVerticalPanel();
    titleCol.SetName(n"EdgerunnersTitleCol");
    titleCol.SetFitToContent(true);
    titleCol.SetChildOrder(inkEChildOrder.Forward);
    titleCol.SetHAlign(inkEHorizontalAlign.Left);
    titleCol.Reparent(listPanel);
    titleWidget.Reparent(titleCol, 0);
    this.m_edgerunnersTitleCol = titleCol;

    let barRow: ref<inkHorizontalPanel> = new inkHorizontalPanel();
    barRow.SetName(n"EdgerunnersDavidBarRow");
    barRow.SetFitToContent(true);
    barRow.SetMargin(0.0, 6.0, 0.0, 0.0);
    barRow.Reparent(titleCol, 1);

    let trackCanvas: ref<inkCanvas> = new inkCanvas();
    trackCanvas.SetName(n"EdgerunnersDavidBarTrack");
    trackCanvas.SetSize(220.0, 12.0);
    trackCanvas.SetVAlign(inkEVerticalAlign.Center);
    trackCanvas.Reparent(barRow);

    let bgRect: ref<inkRectangle> = new inkRectangle();
    bgRect.SetName(n"EdgerunnersDavidBarBg");
    bgRect.SetSize(220.0, 12.0);
    let bgColor: HDRColor;
    bgColor.Red = 0.12; bgColor.Green = 0.12; bgColor.Blue = 0.14; bgColor.Alpha = 0.85;
    bgRect.SetTintColor(bgColor);
    bgRect.Reparent(trackCanvas);

    let fillRect: ref<inkRectangle> = new inkRectangle();
    fillRect.SetName(n"EdgerunnersDavidBarFill");
    fillRect.SetSize(220.0, 12.0);
    fillRect.Reparent(trackCanvas);

    let txt: ref<inkText> = new inkText();
    txt.SetName(n"EdgerunnersDavidBarText");
    txt.SetFontFamily("base\\gameplay\\gui\\fonts\\blender\\blender.inkfontfamily", n"Medium");
    txt.SetFontSize(26);
    txt.SetLetterCase(textLetterCase.OriginalCase);
    txt.SetFitToContent(true);
    txt.SetMargin(10.0, 0.0, 0.0, 0.0);
    txt.SetVAlign(inkEVerticalAlign.Center);
    txt.Reparent(barRow);

    this.m_edgerunnersDavidBarRow = barRow;
    this.m_edgerunnersDavidBarFill = fillRect;
    this.m_edgerunnersDavidBarText = txt;
  }
  let ratio: Float = ClampF(fillRatio, 0.0, 1.0);
  let fillColor: HDRColor;
  if isUrgent {
    fillColor.Red = 1.0; fillColor.Green = 0.22; fillColor.Blue = 0.22; fillColor.Alpha = 1.0;
  } else {
    fillColor.Red = 1.0; fillColor.Green = 0.78; fillColor.Blue = 0.20; fillColor.Alpha = 1.0;
  }
  if IsDefined(this.m_edgerunnersDavidBarFill) {
    this.m_edgerunnersDavidBarFill.SetSize(220.0 * ratio, 12.0);
    this.m_edgerunnersDavidBarFill.SetTintColor(fillColor);
  }
  if IsDefined(this.m_edgerunnersDavidBarText) {
    this.m_edgerunnersDavidBarText.SetText(displayText);
    this.m_edgerunnersDavidBarText.SetTintColor(fillColor);
  }
  if IsDefined(this.m_edgerunnersDavidBarRow) {
    this.m_edgerunnersDavidBarRow.SetVisible(true);
  }
  return displayText;
}

@wrapMethod(QuestTrackerObjectiveLogicController)
public func SetData(const objectiveTitle: script_ref<String>, isTracked: Bool, isOptional: Bool, currentCounter: Int32, totalCounter: Int32, objectiveEntry: wref<JournalQuestObjective>, isQuestType: Bool) -> Void {
  wrappedMethod(objectiveTitle, isTracked, isOptional, currentCounter, totalCounter, objectiveEntry, isQuestType);
  let showBar: Bool = false;
  let barLabel: String = "";
  let hpPct: Int32 = 0;
  let secsLeft: Int32 = 0;
  if IsDefined(objectiveEntry) {
    let objId: String = objectiveEntry.GetId();
    if Equals(objId, "04_corpo_plaza") {
      barLabel = "David";
      let gi: GameInstance = GetGameInstance();
      let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
      if IsDefined(qs)
        && qs.GetFact(EdgerunnersFacts.DavidCountdownActive()) == 1
        && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0
        && (!IsDefined(encSys) || !encSys.IsCorpoPlazaActive()) {
        showBar = true;
        hpPct = qs.GetFact(EdgerunnersFacts.DavidStartingHpPct());
        secsLeft = qs.GetFact(EdgerunnersFacts.DavidSecondsLeft());
      }
    } else if Equals(objId, "03b_save_kiwi") {
      barLabel = "Kiwi";
      let gi: GameInstance = GetGameInstance();
      let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
      if IsDefined(qs)
        && qs.GetFact(EdgerunnersFacts.KiwiCountdownActive()) == 1
        && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0
        && qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 0
        && (!IsDefined(encSys) || !encSys.IsGasStationAmbushRunning()) {
        showBar = true;
        hpPct = qs.GetFact(EdgerunnersFacts.KiwiStartingHpPct());
        secsLeft = qs.GetFact(EdgerunnersFacts.KiwiSecondsLeft());
      }
    }
  }
  this.UpdateEdgerunnersHealthBar(showBar, barLabel, hpPct, secsLeft);
}

@addField(QuestTrackerGameController)
private let m_edgerunnersObjectiveText: ref<inkText>;

@addField(QuestTrackerGameController)
private let m_edgerunnersFaradayCombatBarRow: ref<inkHorizontalPanel>;

@addField(QuestTrackerGameController)
private let m_edgerunnersFaradayCombatBarFill: ref<inkRectangle>;

@addField(QuestTrackerGameController)
private let m_edgerunnersFaradayCombatBarText: ref<inkText>;

@addField(QuestTrackerGameController)
private let m_edgerunnersTrackerListenerID: Uint32;

@addField(QuestTrackerGameController)
private let m_edgerunnersDavidTimerListenerID: Uint32;

@addField(QuestTrackerGameController)
private let m_edgerunnersDavidActiveListenerID: Uint32;

@addField(QuestTrackerGameController)
private let m_edgerunnersKiwiTimerListenerID: Uint32;

@addField(QuestTrackerGameController)
private let m_edgerunnersKiwiActiveListenerID: Uint32;

@addField(QuestTrackerGameController)
private let m_edgerunnersFaradayActiveListenerID: Uint32;

@addField(QuestTrackerGameController)
private let m_edgerunnersFaradaySecListenerID: Uint32;

@addMethod(QuestTrackerGameController)
public func OnEdgerunnersTrackerSeqChanged(value: Int32) -> Void {
  this.UpdateTrackerData();
}

@addMethod(QuestTrackerGameController)
public func OnEdgerunnersDavidTimerChanged(value: Int32) -> Void {
  if !IsDefined(this.m_player) {
    return;
  }
  let gi: GameInstance = this.m_player.GetGame();
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  let showBar: Bool = IsDefined(qs)
    && qs.GetFact(EdgerunnersFacts.DavidCountdownActive()) == 1
    && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0
    && (!IsDefined(encSys) || !encSys.IsCorpoPlazaActive());
  let hpPct: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.DavidStartingHpPct()) : 0;
  let secsLeft: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.DavidSecondsLeft()) : 0;

  let count: Int32 = inkCompoundRef.GetNumChildren(this.m_ObjectiveContainer);
  let i: Int32 = 0;
  let renderedDavid: String = "";
  while i < count {
    let w: wref<inkWidget> = inkCompoundRef.GetWidgetByIndex(this.m_ObjectiveContainer, i);
    if IsDefined(w) {
      let ctrl: wref<QuestTrackerObjectiveLogicController> = w.GetController() as QuestTrackerObjectiveLogicController;
      if IsDefined(ctrl) {
        let entry: wref<JournalQuestObjective> = ctrl.GetObjectiveEntry();
        if IsDefined(entry) && Equals(entry.GetId(), "04_corpo_plaza") {
          renderedDavid = ctrl.UpdateEdgerunnersHealthBar(showBar, "David", hpPct, secsLeft);
        }
      }
    }
    i += 1;
  }
  if IsDefined(encSys) {
    encSys.RecordTrackerBarState("David", showBar && NotEquals(renderedDavid, ""), renderedDavid);
  }
}

@addMethod(QuestTrackerGameController)
public func OnEdgerunnersKiwiTimerChanged(value: Int32) -> Void {
  if !IsDefined(this.m_player) {
    return;
  }
  let gi: GameInstance = this.m_player.GetGame();
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  let showBar: Bool = IsDefined(qs)
    && qs.GetFact(EdgerunnersFacts.KiwiCountdownActive()) == 1
    && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0
    && qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 0
    && (!IsDefined(encSys) || !encSys.IsGasStationAmbushRunning());
  let hpPct: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiStartingHpPct()) : 0;
  let secsLeft: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiSecondsLeft()) : 0;

  let count: Int32 = inkCompoundRef.GetNumChildren(this.m_ObjectiveContainer);
  let i: Int32 = 0;
  let renderedKiwi: String = "";
  while i < count {
    let w: wref<inkWidget> = inkCompoundRef.GetWidgetByIndex(this.m_ObjectiveContainer, i);
    if IsDefined(w) {
      let ctrl: wref<QuestTrackerObjectiveLogicController> = w.GetController() as QuestTrackerObjectiveLogicController;
      if IsDefined(ctrl) {
        let entry: wref<JournalQuestObjective> = ctrl.GetObjectiveEntry();
        if IsDefined(entry) && Equals(entry.GetId(), "03b_save_kiwi") {
          renderedKiwi = ctrl.UpdateEdgerunnersHealthBar(showBar, "Kiwi", hpPct, secsLeft);
        }
      }
    }
    i += 1;
  }
  if IsDefined(encSys) {
    encSys.RecordTrackerBarState("Kiwi", showBar && NotEquals(renderedKiwi, ""), renderedKiwi);
  }
}

@addMethod(QuestTrackerGameController)
private func UpdateEdgerunnersFaradayCombatBar(gi: GameInstance, showBar: Bool, evacActive: Int32, secsLeft: Int32) -> String {
  let displayText: String = "";
  let fillRatio: Float = 0.0;
  let isUrgent: Bool = false;
  if evacActive == 2 {
    displayText = "AV Leaving!";
    fillRatio = 1.0;
    isUrgent = true;
  } else if evacActive == 1 {
    let mins: Int32 = secsLeft / 60;
    let secs: Int32 = secsLeft % 60;
    let secStr: String = secs < 10 ? s"0\(secs)" : s"\(secs)";
    displayText = s"Faraday Evac: \(mins):\(secStr)";
    fillRatio = ClampF(Cast<Float>(secsLeft) / Cast<Float>(EdgerunnersConfig.FaradayEvacCountdownSeconds()), 0.0, 1.0);
    isUrgent = secsLeft <= 15;
  }
  if !showBar || Equals(displayText, "") {
    if IsDefined(this.m_edgerunnersFaradayCombatBarRow) {
      this.m_edgerunnersFaradayCombatBarRow.SetVisible(false);
    }
    return "";
  }
  if !IsDefined(this.m_edgerunnersFaradayCombatBarRow) {
    let host: ref<inkCompoundWidget> = inkWidgetRef.Get(this.m_questTrackerContainer) as inkCompoundWidget;
    if !IsDefined(host) {
      host = this.GetRootCompoundWidget();
    }
    if IsDefined(host) {
      let row: ref<inkHorizontalPanel> = new inkHorizontalPanel();
      row.SetName(n"EdgerunnersFaradayCombatBarRow");
      row.SetHAlign(inkEHorizontalAlign.Left);
      row.SetVAlign(inkEVerticalAlign.Center);
      row.SetMargin(0.0, 128.0, 0.0, 0.0);
      row.Reparent(host);

      let track: ref<inkCanvas> = new inkCanvas();
      track.SetSize(160.0, 14.0);
      track.SetVAlign(inkEVerticalAlign.Center);
      track.SetMargin(0.0, 0.0, 12.0, 0.0);
      track.Reparent(row);

      let bg: ref<inkRectangle> = new inkRectangle();
      bg.SetSize(160.0, 14.0);
      let bgCol: HDRColor;
      bgCol.Red = 0.14; bgCol.Green = 0.14; bgCol.Blue = 0.16; bgCol.Alpha = 0.85;
      bg.SetTintColor(bgCol);
      bg.Reparent(track);

      let fill: ref<inkRectangle> = new inkRectangle();
      fill.SetSize(160.0, 14.0);
      fill.Reparent(track);

      let label: ref<inkText> = new inkText();
      label.SetFontFamily("base\\gameplay\\gui\\fonts\\blender\\blender.inkfontfamily", n"Medium");
      label.SetFontSize(28);
      label.SetLetterCase(textLetterCase.OriginalCase);
      label.SetFitToContent(true);
      label.Reparent(row);

      this.m_edgerunnersFaradayCombatBarRow = row;
      this.m_edgerunnersFaradayCombatBarFill = fill;
      this.m_edgerunnersFaradayCombatBarText = label;
    }
  }
  if IsDefined(this.m_edgerunnersFaradayCombatBarRow) {
    let barCol: HDRColor;
    if isUrgent {
      barCol.Red = 1.0; barCol.Green = 0.24; barCol.Blue = 0.20; barCol.Alpha = 1.0;
    } else {
      barCol.Red = 0.98; barCol.Green = 0.72; barCol.Blue = 0.18; barCol.Alpha = 1.0;
    }
    if IsDefined(this.m_edgerunnersFaradayCombatBarFill) {
      this.m_edgerunnersFaradayCombatBarFill.SetSize(ClampF(fillRatio, 0.0, 1.0) * 160.0, 14.0);
      this.m_edgerunnersFaradayCombatBarFill.SetTintColor(barCol);
    }
    if IsDefined(this.m_edgerunnersFaradayCombatBarText) {
      this.m_edgerunnersFaradayCombatBarText.SetText(displayText);
      this.m_edgerunnersFaradayCombatBarText.SetTintColor(barCol);
    }
    this.m_edgerunnersFaradayCombatBarRow.SetVisible(true);
    return displayText;
  }
  return "";
}

@addMethod(QuestTrackerGameController)
private func GetEdgerunnersGameInstance() -> GameInstance {
  let playerObj: ref<GameObject> = this.m_player;
  if !IsDefined(playerObj) {
    playerObj = this.GetPlayerControlledObject();
  }
  if IsDefined(playerObj) {
    return playerObj.GetGame();
  }
  return GetGameInstance();
}

@addMethod(QuestTrackerGameController)
private func EnsureEdgerunnersListenersRegistered() -> Void {
  let gi: GameInstance = this.GetEdgerunnersGameInstance();
  let encSysReg: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  if IsDefined(encSysReg) {
    encSysReg.RegisterQuestTrackerController(this);
  }
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  if !IsDefined(qs) {
    return;
  }
  if this.m_edgerunnersTrackerListenerID == 0u {
    this.m_edgerunnersTrackerListenerID = qs.RegisterListener(EdgerunnersFacts.HudTrackerSeq(), this, n"OnEdgerunnersTrackerSeqChanged");
  }
  if this.m_edgerunnersDavidTimerListenerID == 0u {
    this.m_edgerunnersDavidTimerListenerID = qs.RegisterListener(EdgerunnersFacts.DavidSecondsLeft(), this, n"OnEdgerunnersDavidTimerChanged");
  }
  if this.m_edgerunnersDavidActiveListenerID == 0u {
    this.m_edgerunnersDavidActiveListenerID = qs.RegisterListener(EdgerunnersFacts.DavidCountdownActive(), this, n"OnEdgerunnersDavidTimerChanged");
  }
  if this.m_edgerunnersKiwiTimerListenerID == 0u {
    this.m_edgerunnersKiwiTimerListenerID = qs.RegisterListener(EdgerunnersFacts.KiwiSecondsLeft(), this, n"OnEdgerunnersKiwiTimerChanged");
  }
  if this.m_edgerunnersKiwiActiveListenerID == 0u {
    this.m_edgerunnersKiwiActiveListenerID = qs.RegisterListener(EdgerunnersFacts.KiwiCountdownActive(), this, n"OnEdgerunnersKiwiTimerChanged");
  }
  if this.m_edgerunnersFaradayActiveListenerID == 0u {
    this.m_edgerunnersFaradayActiveListenerID = qs.RegisterListener(EdgerunnersFacts.FaradayEvacActive(), this, n"OnEdgerunnersFaradayTimerChanged");
  }
  if this.m_edgerunnersFaradaySecListenerID == 0u {
    this.m_edgerunnersFaradaySecListenerID = qs.RegisterListener(EdgerunnersFacts.FaradayEvacSecondsLeft(), this, n"OnEdgerunnersFaradayTimerChanged");
  }
}

@addMethod(QuestTrackerGameController)
public func OnEdgerunnersFaradayTimerChanged(value: Int32) -> Void {
  let gi: GameInstance = this.GetEdgerunnersGameInstance();
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  let evacActive: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FaradayEvacActive()) : 0;
  let fKilled: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FaradayKilled()) : 0;
  let fEscaped: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FaradayEscaped()) : 0;
  let showBar: Bool = (evacActive == 1 || evacActive == 2) && fKilled == 0 && fEscaped == 0;
  let secsLeft: Int32 = IsDefined(qs) ? Max(0, qs.GetFact(EdgerunnersFacts.FaradayEvacSecondsLeft())) : 0;

  let useCombatBar: Bool = (IsDefined(this.m_edgerunnersObjectiveText) && this.m_edgerunnersObjectiveText.IsVisible())
    || (IsDefined(encSys) && encSys.HasActiveHudTrackerStage());
  if useCombatBar {
    let renderedCombat: String = this.UpdateEdgerunnersFaradayCombatBar(gi, showBar, evacActive, secsLeft);
    if IsDefined(encSys) {
      encSys.RecordTrackerBarState("Faraday", showBar && NotEquals(renderedCombat, ""), renderedCombat);
    }
    return;
  }
  if IsDefined(this.m_edgerunnersFaradayCombatBarRow) {
    this.m_edgerunnersFaradayCombatBarRow.SetVisible(false);
  }

  let displayText: String = "";
  let fillRatio: Float = 0.0;
  let isUrgent: Bool = false;
  if evacActive == 2 {
    displayText = "AV Leaving!";
    fillRatio = 1.0;
    isUrgent = true;
  } else if evacActive == 1 {
    let mins: Int32 = secsLeft / 60;
    let secs: Int32 = secsLeft % 60;
    let secStr: String = secs < 10 ? s"0\(secs)" : s"\(secs)";
    displayText = s"Faraday Evac: \(mins):\(secStr)";
    fillRatio = ClampF(Cast<Float>(secsLeft) / Cast<Float>(EdgerunnersConfig.FaradayEvacCountdownSeconds()), 0.0, 1.0);
    isUrgent = secsLeft <= 15;
  }

  let count: Int32 = inkCompoundRef.GetNumChildren(this.m_ObjectiveContainer);
  let i: Int32 = 0;
  let renderedFaraday: String = "";
  while i < count {
    let w: wref<inkWidget> = inkCompoundRef.GetWidgetByIndex(this.m_ObjectiveContainer, i);
    if IsDefined(w) {
      let ctrl: wref<QuestTrackerObjectiveLogicController> = w.GetController() as QuestTrackerObjectiveLogicController;
      if IsDefined(ctrl) {
        let entry: wref<JournalQuestObjective> = ctrl.GetObjectiveEntry();
        if IsDefined(entry) && Equals(entry.GetId(), "04d_finish_faraday") {
          renderedFaraday = ctrl.UpdateEdgerunnersTimerBar(showBar, displayText, fillRatio, isUrgent);
        }
      }
    }
    i += 1;
  }
  if IsDefined(encSys) {
    encSys.RecordTrackerBarState("Faraday", showBar && NotEquals(renderedFaraday, ""), renderedFaraday);
  }
}

@addMethod(QuestTrackerGameController)
private func IsEdgerunnersHudStageActive() -> Bool {
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetEdgerunnersGameInstance());
  return IsDefined(encSys) && encSys.HasActiveHudTrackerStage();
}

@addMethod(QuestTrackerGameController)
private func ApplyEdgerunnersHudTracker() -> Bool {
  this.EnsureEdgerunnersListenersRegistered();
  let gi: GameInstance = this.GetEdgerunnersGameInstance();
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  if !IsDefined(encSys) {
    return false;
  }

  let title: String = encSys.GetLiveTrackerTitle();
  if NotEquals(title, "") {
    let objText: String = encSys.GetLiveTrackerObjectiveText();
    inkCompoundRef.RemoveAllChildren(this.m_ObjectiveContainer);
    this.m_bufferedEntry = null;
    this.m_bufferedPhase = null;
    this.m_bufferedQuest = null;

    inkWidgetRef.SetVisible(this.m_questTrackerContainer, true);
    inkTextRef.SetText(this.m_QuestTitle, title);
    inkWidgetRef.SetState(this.m_QuestTitle, n"Quest");

    if !IsDefined(this.m_edgerunnersObjectiveText) {
      let host: ref<inkCompoundWidget> = inkWidgetRef.Get(this.m_questTrackerContainer) as inkCompoundWidget;
      if !IsDefined(host) {
        host = this.GetRootCompoundWidget();
      }
      if IsDefined(host) {
        let txt: ref<inkText> = new inkText();
        txt.SetName(n"EdgerunnersObjectiveText");
        txt.SetFontFamily("base\\gameplay\\gui\\fonts\\blender\\blender.inkfontfamily", n"Medium");
        txt.SetFontSize(34);
        txt.SetLetterCase(textLetterCase.OriginalCase);
        txt.SetFitToContent(true);
        txt.SetMargin(0.0, 82.0, 0.0, 0.0);
        let tint: HDRColor;
        tint.Red = 1.0; tint.Green = 0.85; tint.Blue = 0.30; tint.Alpha = 1.0;
        txt.SetTintColor(tint);
        txt.Reparent(host);
        this.m_edgerunnersObjectiveText = txt;
      }
    }

    if IsDefined(this.m_edgerunnersObjectiveText) {
      this.m_edgerunnersObjectiveText.SetText(objText);
      this.m_edgerunnersObjectiveText.SetVisible(NotEquals(objText, ""));
    }
    this.OnEdgerunnersFaradayTimerChanged(0);
    return true;
  }

  if IsDefined(this.m_edgerunnersObjectiveText) {
    this.m_edgerunnersObjectiveText.SetVisible(false);
  }
  if IsDefined(this.m_edgerunnersFaradayCombatBarRow) {
    this.m_edgerunnersFaradayCombatBarRow.SetVisible(false);
  }

  // If Nocturne Op55N1 is disabled and still tracked, hide tracker container visually ONLY.
  // NEVER call m_journalManager.UntrackEntry()/TrackEntry()/ChangeEntryState() synchronously
  // inside QuestTrackerGameController callbacks (prevents native JournalManager mutex deadlock!).
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.NocturneDisabled()) == 1 && IsDefined(this.m_journalManager) {
    let tracked: wref<JournalEntry> = this.m_journalManager.GetTrackedEntry();
    let cur: wref<JournalEntry> = tracked;
    let hops: Int32 = 0;
    while IsDefined(cur) && hops < 5 {
      let cid: String = cur.GetId();
      if Equals(cid, "02_sickness") || StrContains(cid, "q115") {
        inkCompoundRef.RemoveAllChildren(this.m_ObjectiveContainer);
        inkWidgetRef.SetVisible(this.m_questTrackerContainer, false);
        inkTextRef.SetText(this.m_QuestTitle, "");
        return true;
      }
      cur = this.m_journalManager.GetParentEntry(cur);
      hops += 1;
    }
  }

  return false;
}

@addMethod(QuestTrackerGameController)
public func OnEdgerunnersPlayerAttach(playerPuppet: ref<GameObject>) -> Void {
  if !IsDefined(playerPuppet) {
    return;
  }
  if !IsDefined(this.m_player) {
    this.m_player = playerPuppet;
  }
  this.EnsureEdgerunnersListenersRegistered();
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(playerPuppet.GetGame());
  if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FaradayEvacActive()) > 0 {
    this.OnEdgerunnersFaradayTimerChanged(0);
  }
}

@addMethod(QuestTrackerGameController)
protected cb func OnPlayerAttach(playerPuppet: ref<GameObject>) -> Bool {
  this.OnEdgerunnersPlayerAttach(playerPuppet);
  return true;
}

@wrapMethod(QuestTrackerGameController)
protected cb func OnInitialize() -> Bool {
  let res: Bool = wrappedMethod();
  this.EnsureEdgerunnersListenersRegistered();
  this.UpdateTrackerData();
  return res;
}

@wrapMethod(QuestTrackerGameController)
protected cb func OnUninitialize() -> Bool {
  let giUninit: GameInstance = this.GetEdgerunnersGameInstance();
  let encSysUninit: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(giUninit);
  if IsDefined(encSysUninit) {
    encSysUninit.UnregisterQuestTrackerController(this);
  }
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(giUninit);
  if IsDefined(qs) {
    if this.m_edgerunnersTrackerListenerID != 0u {
      qs.UnregisterListener(EdgerunnersFacts.HudTrackerSeq(), this.m_edgerunnersTrackerListenerID);
      this.m_edgerunnersTrackerListenerID = 0u;
    }
    if this.m_edgerunnersDavidTimerListenerID != 0u {
      qs.UnregisterListener(EdgerunnersFacts.DavidSecondsLeft(), this.m_edgerunnersDavidTimerListenerID);
      this.m_edgerunnersDavidTimerListenerID = 0u;
    }
    if this.m_edgerunnersDavidActiveListenerID != 0u {
      qs.UnregisterListener(EdgerunnersFacts.DavidCountdownActive(), this.m_edgerunnersDavidActiveListenerID);
      this.m_edgerunnersDavidActiveListenerID = 0u;
    }
    if this.m_edgerunnersKiwiTimerListenerID != 0u {
      qs.UnregisterListener(EdgerunnersFacts.KiwiSecondsLeft(), this.m_edgerunnersKiwiTimerListenerID);
      this.m_edgerunnersKiwiTimerListenerID = 0u;
    }
    if this.m_edgerunnersKiwiActiveListenerID != 0u {
      qs.UnregisterListener(EdgerunnersFacts.KiwiCountdownActive(), this.m_edgerunnersKiwiActiveListenerID);
      this.m_edgerunnersKiwiActiveListenerID = 0u;
    }
    if this.m_edgerunnersFaradayActiveListenerID != 0u {
      qs.UnregisterListener(EdgerunnersFacts.FaradayEvacActive(), this.m_edgerunnersFaradayActiveListenerID);
      this.m_edgerunnersFaradayActiveListenerID = 0u;
    }
    if this.m_edgerunnersFaradaySecListenerID != 0u {
      qs.UnregisterListener(EdgerunnersFacts.FaradayEvacSecondsLeft(), this.m_edgerunnersFaradaySecListenerID);
      this.m_edgerunnersFaradaySecListenerID = 0u;
    }
  }
  return wrappedMethod();
}

@wrapMethod(QuestTrackerGameController)
private func UpdateTrackerData() -> Void {
  this.EnsureEdgerunnersListenersRegistered();
  if this.ApplyEdgerunnersHudTracker() {
    return;
  }
  wrappedMethod();
  this.OnEdgerunnersDavidTimerChanged(0);
  this.OnEdgerunnersKiwiTimerChanged(0);
  this.OnEdgerunnersFaradayTimerChanged(0);
}

@wrapMethod(QuestTrackerGameController)
protected cb func OnStateChanges(hash: Uint32, className: CName, notifyOption: JournalNotifyOption, changeType: JournalChangeType) -> Bool {
  if this.IsEdgerunnersHudStageActive() {
    this.UpdateTrackerData();
    return true;
  }
  return wrappedMethod(hash, className, notifyOption, changeType);
}

@wrapMethod(QuestTrackerGameController)
protected cb func OnTrackedEntryChanges(hash: Uint32, className: CName, notifyOption: JournalNotifyOption, changeType: JournalChangeType) -> Bool {
  if this.IsEdgerunnersHudStageActive() {
    this.UpdateTrackerData();
    return true;
  }
  return wrappedMethod(hash, className, notifyOption, changeType);
}

// =============================================================================
// Bulletproof Native DialogChoiceHubs Injection (InteractionUIBase / dialogWidgetGameController)
// Prevents C++ DialogVisualizerLogic (0x01CCE8D0) from wiping active custom dialog hubs
// to empty/-1 while always deferring 100% to any real vanilla .scene dialog or chair prompt.
// =============================================================================

@wrapMethod(InteractionUIBase)
protected cb func OnDialogsData(value: Variant) -> Bool {
  let playerObj: ref<GameObject> = this.GetPlayerControlledObject();
  if IsDefined(playerObj) {
    let gi: GameInstance = playerObj.GetGame();
    let incoming: DialogChoiceHubs = FromVariant<DialogChoiceHubs>(value);
    let playerPuppet: ref<PlayerPuppet> = playerObj as PlayerPuppet;
    let inHighSceneTier: Bool = IsDefined(playerPuppet) && PlayerPuppet.GetSceneTier(playerPuppet) >= 3;
    if !inHighSceneTier && EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi) && ArraySize(incoming.choiceHubs) > 0 {
      let filtered: array<ListChoiceHubData>;
      let strippedAny: Bool = false;
      let i: Int32 = 0;
      while i < ArraySize(incoming.choiceHubs) {
        if EdgerunnersEncounterSystem.IsJohnnyOwnedDialogHub(incoming.choiceHubs[i]) {
          strippedAny = true;
        } else {
          ArrayPush(filtered, incoming.choiceHubs[i]);
        }
        i += 1;
      }
      if strippedAny {
        incoming.choiceHubs = filtered;
        value = ToVariant(incoming);
      }
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSys) && encSys.HasActiveCustomDialogHub() {
      if ArraySize(incoming.choiceHubs) == 0 {
        let customHubs: DialogChoiceHubs = encSys.GetActiveCustomDialogHubs();
        value = ToVariant(customHubs);
      }
    }
  }
  return wrappedMethod(value);
}

@wrapMethod(dialogWidgetGameController)
protected cb func OnDialogsActivateHub(activeHubId: Int32) -> Bool {
  if activeHubId <= 0 {
    let playerObj: ref<GameObject> = this.GetPlayerControlledObject();
    if IsDefined(playerObj) {
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(playerObj.GetGame());
      if IsDefined(encSys) && encSys.HasActiveCustomDialogHub() {
        let customId: Int32 = encSys.GetActiveDialogHubID();
        let hubCount: Int32 = ArraySize(this.m_data.choiceHubs);
        if hubCount == 0 || (hubCount == 1 && this.m_data.choiceHubs[0].id == customId) {
          activeHubId = customId;
        }
      }
    }
  }
  return wrappedMethod(activeHubId);
}

@wrapMethod(dialogWidgetGameController)
protected cb func OnDialogsSelectIndex(index: Int32) -> Bool {
  if index < 0 {
    let playerObj: ref<GameObject> = this.GetPlayerControlledObject();
    if IsDefined(playerObj) {
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(playerObj.GetGame());
      if IsDefined(encSys) && encSys.HasActiveCustomDialogHub() {
        let customId: Int32 = encSys.GetActiveDialogHubID();
        let hubCount: Int32 = ArraySize(this.m_data.choiceHubs);
        if hubCount == 0 || (hubCount == 1 && this.m_data.choiceHubs[0].id == customId) {
          index = encSys.GetActiveDialogSelectedIndex();
        }
      }
    }
  }
  return wrappedMethod(index);
}

@wrapMethod(MessengerDialogViewController)
private func ActivateReply(target: ref<ListItemController>) -> Void {
  let replyId: String = "";
  if IsDefined(target) {
    let data: ref<JournalEntryListItemData> = target.GetData() as JournalEntryListItemData;
    if IsDefined(data) && IsDefined(data.m_entry) {
      replyId = data.m_entry.GetId();
    }
  }
  wrappedMethod(target);
  if Equals(replyId, "reply_think") || Equals(replyId, "reply_no_choice") || Equals(replyId, "reply_block") {
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(GetGameInstance());
    if IsDefined(encSys) {
      encSys.OnFaradaySmsReplySelected(replyId);
    }
  } else if Equals(replyId, "reply_regina_rebecca_not_psycho") {
    let encSysR: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(GetGameInstance());
    if IsDefined(encSysR) {
      encSysR.OnReginaRebeccaSmsReplySelected();
    }
  } else if Equals(replyId, "reply_regina_lucy_not_psycho") {
    let encSysL: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(GetGameInstance());
    if IsDefined(encSysL) {
      encSysL.OnReginaLucySmsReplySelected();
    }
  } else if Equals(replyId, "reply_ozob_come_over") || Equals(replyId, "reply_ozob_not_now") {
    let encSysO: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(GetGameInstance());
    if IsDefined(encSysO) {
      encSysO.OnOzobRomanceSmsReplySelected(replyId);
    }
  }
}

@wrapMethod(LiftDevice)
protected cb func OnGoToFloor(evt: ref<GoToFloor>) -> Bool {
  let gi: GameInstance = this.GetGame();
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  if IsDefined(qs)
    && IsDefined(encSys)
    && encSys.IsEmbersTrapActive(qs)
    && (this.IsPlayerInsideLift()
      || LiftDevice.IsPlayerInsideElevator(gi)
      || Vector4.Distance2D(this.GetWorldPosition(), EdgerunnersConfig.EmbersElevatorCenterPosition()) <= 5.0) {
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    let player: ref<GameObject> = IsDefined(ps) ? ps.GetLocalPlayerControlledGameObject() : null;
    if IsDefined(player) && Vector4.Distance2D(player.GetWorldPosition(), EdgerunnersConfig.EmbersElevatorCenterPosition()) <= 3.0 {
      encSys.TriggerEmbersElevatorTrap();
      return true;
    }
  }
  return wrappedMethod(evt);
}

// =============================================================================
// Conditional Claire Afterlife Bar Menu: Hide David Martinez Drink Until David Dies
// (Vendors.wat_lch_foodshop_01 / Items.TopQualityAlcohol10) on new & existing saves.
// =============================================================================

@addMethod(Vendor)
private func IsEdgerunnersClaireAfterlifeBar() -> Bool {
  if this.m_tweakID == t"Vendors.wat_lch_foodshop_01" {
    return true;
  }
  return IsDefined(this.m_vendorRecord) && this.m_vendorRecord.GetID() == t"Vendors.wat_lch_foodshop_01";
}

@addMethod(Vendor)
private func ShouldHideEdgerunnersDavidDrink() -> Bool {
  return !EdgerunnersStateSystem.IsDavidDead(this.m_gameInstance);
}

@addMethod(Vendor)
private func StripEdgerunnersDavidDrinkFromStock() -> Void {
  if !this.IsEdgerunnersClaireAfterlifeBar() || !this.ShouldHideEdgerunnersDavidDrink() {
    return;
  }
  let removedAny: Bool = false;
  let i: Int32 = ArraySize(this.m_stock) - 1;
  while i >= 0 {
    if ItemID.GetTDBID(this.m_stock[i].itemID) == t"Items.TopQualityAlcohol10" {
      ArrayErase(this.m_stock, i);
      removedAny = true;
    }
    i -= 1;
  }
  if removedAny {
    this.m_inventoryInit = false;
  }
}

@addMethod(Vendor)
private func EnsureEdgerunnersDavidDrinkInStock() -> Void {
  if !this.IsEdgerunnersClaireAfterlifeBar()
    || this.ShouldHideEdgerunnersDavidDrink()
    || !this.m_stockInit
    || !IsDefined(this.m_vendorRecord) {
    return;
  }
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.m_gameInstance);
  if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.ClaireDrinkRestored()) != 0 {
    return;
  }
  let player: ref<PlayerPuppet> = GetPlayer(this.m_gameInstance);
  if !IsDefined(player) {
    return;
  }
  if this.GetItemIndex(ItemID.FromTDBID(t"Items.TopQualityAlcohol10")) != -1 {
    qs.SetFact(EdgerunnersFacts.ClaireDrinkRestored(), 1);
    return;
  }
  let itemPool: array<wref<VendorItem_Record>>;
  this.m_vendorRecord.ItemStock(itemPool);
  let i: Int32 = 0;
  let restoredAny: Bool = false;
  while i < ArraySize(itemPool) {
    let vendorItem: wref<VendorItem_Record> = itemPool[i];
    if IsDefined(vendorItem) && IsDefined(vendorItem.Item()) && vendorItem.Item().GetID() == t"Items.TopQualityAlcohol10" {
      let stacks: array<SItemStack>;
      this.CreateStacksFromVendorItem(stacks, vendorItem, player);
      let j: Int32 = 0;
      while j < ArraySize(stacks) {
        this.AddItemsToStock(stacks[j]);
        restoredAny = true;
        j += 1;
      }
    }
    i += 1;
  }
  if restoredAny {
    this.m_inventoryInit = false;
    qs.SetFact(EdgerunnersFacts.ClaireDrinkRestored(), 1);
  }
}

@wrapMethod(Vendor)
private func CreateStacksFromVendorItem(out outputStacks: array<SItemStack>, vendorItem: wref<VendorItem_Record>, player: ref<PlayerPuppet>) -> Void {
  if this.IsEdgerunnersClaireAfterlifeBar()
    && this.ShouldHideEdgerunnersDavidDrink()
    && IsDefined(vendorItem)
    && IsDefined(vendorItem.Item())
    && vendorItem.Item().GetID() == t"Items.TopQualityAlcohol10" {
    return;
  }
  wrappedMethod(outputStacks, vendorItem, player);
}

@wrapMethod(Vendor)
public func OnRestored(gameInstance: GameInstance, forceReinit: Bool) -> Void {
  wrappedMethod(gameInstance, forceReinit);
  this.StripEdgerunnersDavidDrinkFromStock();
  this.EnsureEdgerunnersDavidDrinkInStock();
}

@wrapMethod(Vendor)
private func FillVendorInventory(allowRegeneration: Bool) -> Void {
  this.StripEdgerunnersDavidDrinkFromStock();
  this.EnsureEdgerunnersDavidDrinkInStock();
  wrappedMethod(allowRegeneration);
  this.StripEdgerunnersDavidDrinkFromStock();
}

@wrapMethod(Vendor)
public func GetItemsForSale(checkPlayerCanBuy: Bool) -> array<SItemStack> {
  this.StripEdgerunnersDavidDrinkFromStock();
  this.EnsureEdgerunnersDavidDrinkInStock();
  let items: array<SItemStack> = wrappedMethod(checkPlayerCanBuy);
  if this.IsEdgerunnersClaireAfterlifeBar() && this.ShouldHideEdgerunnersDavidDrink() {
    let i: Int32 = ArraySize(items) - 1;
    while i >= 0 {
      if ItemID.GetTDBID(items[i].itemID) == t"Items.TopQualityAlcohol10" {
        ArrayErase(items, i);
      }
      i -= 1;
    }
  }
  return items;
}
