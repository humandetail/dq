export const m3ContentVersion = "td3-17.2.6";
export const m3ConfigVersion = "td3-17.2.6-config-1";
export const m3SaveFormatVersion = 4;
export const m3Persistence = { database: "td3-17.2.6", lock: "td3-17.2.6:profile:default:writer", slot: "current" };
export const previousM3 = {
  database: "td3-m3", lock: "td3-m3:profile:default:writer", slot: "current",
  contentVersion: "m3-dev-1", configVersion: "m3-config-1", formatVersion: 3,
} as const;
