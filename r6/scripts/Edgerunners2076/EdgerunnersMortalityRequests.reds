// Global-namespace ScriptableSystemRequest classes (intentionally NO `module` declaration)
// so REDengine's C++ ScriptableSystem::QueueRequest resolves "On" + GetClassName()
// to OnEdgerunnersPuppetStripGodModeRequest / OnEdgerunnersJohnnySuppressRequest.

public class EdgerunnersPuppetStripGodModeRequest extends ScriptableSystemRequest {
  public let puppet: wref<NPCPuppet>;
}

public class EdgerunnersJohnnySuppressRequest extends ScriptableSystemRequest {
  public let puppet: wref<NPCPuppet>;
}

public class EdgerunnersTraumaAvAttachedRequest extends ScriptableSystemRequest {
  public let av: wref<VehicleObject>;
}

public class EdgerunnersH10PillBottleAttachedRequest extends ScriptableSystemRequest {
  public let obj: wref<GameObject>;
}

public class EdgerunnersPreAttachReviveRequest extends ScriptableSystemRequest {
  public let puppet: wref<NPCPuppet>;
}
