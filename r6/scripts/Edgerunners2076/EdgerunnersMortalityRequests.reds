// Global-namespace ScriptableSystemRequest classes (intentionally NO `module` declaration)
// so REDengine's C++ ScriptableSystem::QueueRequest resolves "On" + GetClassName()
// to OnEdgerunnersPuppetStripGodModeRequest / OnEdgerunnersJohnnySuppressRequest.

public class EdgerunnersPuppetStripGodModeRequest extends ScriptableSystemRequest {
  public let puppet: wref<NPCPuppet>;
}

public class EdgerunnersJohnnySuppressRequest extends ScriptableSystemRequest {
  public let puppet: wref<NPCPuppet>;
}
