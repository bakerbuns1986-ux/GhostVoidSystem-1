module GVS.GhostVoid

public class GVSStateSystem extends ScriptableSystem {
  private persistent let m_voidEnergy: Float = 100.0;
  private persistent let m_maxVoidEnergy: Float = 100.0;
  private persistent let m_stability: Float = 100.0;
  private persistent let m_voidAffinity: Int32 = 1;
  private persistent let m_maxVoidAffinity: Int32 = 20;
  private persistent let m_voidPoints: Int32 = 0;
  private persistent let m_ghostStepRangeRank: Int32 = 0;
  private persistent let m_ghostStepEfficiencyRank: Int32 = 0;
  private persistent let m_ghostStepControlRank: Int32 = 0;
  private persistent let m_voidRecoveryStabilityRank: Int32 = 0;

  public static func Get(gi: GameInstance) -> ref<GVSStateSystem> {
    return GameInstance
      .GetScriptableSystemsContainer(gi)
      .Get(n"GVS.GhostVoid.GVSStateSystem") as GVSStateSystem;
  }

  public func GetVoidEnergy() -> Float {
    return this.m_voidEnergy;
  }

  public func GetMaxVoidEnergy() -> Float {
    return this.m_maxVoidEnergy;
  }

  public func GetStability() -> Float {
    return this.m_stability;
  }

  public func GetVoidAffinity() -> Int32 {
    return this.m_voidAffinity;
  }

  public func GetMaxVoidAffinity() -> Int32 {
    return this.m_maxVoidAffinity;
  }

  public func GetVoidPoints() -> Int32 {
    return this.m_voidPoints;
  }

    public func GetGhostStepRangeRank() -> Int32 {
    return this.m_ghostStepRangeRank;
  }

  public func GetGhostStepEfficiencyRank() -> Int32 {
    return this.m_ghostStepEfficiencyRank;
  }

  public func GetGhostStepControlRank() -> Int32 {
    return this.m_ghostStepControlRank;
  }

  public func GetVoidRecoveryStabilityRank() -> Int32 {
    return this.m_voidRecoveryStabilityRank;
  }

  public func SetVoidEnergy(value: Float) -> Void {
    this.m_voidEnergy = MaxF(0.0, MinF(value, this.m_maxVoidEnergy));
  }

  public func SetStability(value: Float) -> Void {
    this.m_stability = MaxF(0.0, MinF(value, 100.0));
  }

  public func SetVoidAffinity(value: Int32) -> Void {
    this.m_voidAffinity = Max(1, Min(value, this.m_maxVoidAffinity));
  }

  public func SetVoidPoints(value: Int32) -> Void {
    this.m_voidPoints = Max(0, value);
  }

    public func SetGhostStepRangeRank(value: Int32) -> Void {
    this.m_ghostStepRangeRank = Max(0, Min(value, 1));
  }

  public func SetGhostStepEfficiencyRank(value: Int32) -> Void {
    this.m_ghostStepEfficiencyRank = Max(0, Min(value, 1));
  }

  public func SetGhostStepControlRank(value: Int32) -> Void {
    this.m_ghostStepControlRank = Max(0, Min(value, 1));
  }

  public func SetVoidRecoveryStabilityRank(value: Int32) -> Void {
    this.m_voidRecoveryStabilityRank = Max(0, Min(value, 1));
  }

  public func AddVoidEnergy(value: Float) -> Void {
    this.SetVoidEnergy(this.m_voidEnergy + value);
  }

  public func AddStability(value: Float) -> Void {
    this.SetStability(this.m_stability + value);
  }

  public func AddVoidAffinity(value: Int32) -> Void {
    this.SetVoidAffinity(this.m_voidAffinity + value);
  }

  public func AddVoidPoints(value: Int32) -> Void {
    this.SetVoidPoints(this.m_voidPoints + value);
  }
}