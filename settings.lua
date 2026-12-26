-- Existing maps can retain their lab inventory layout for the first load.
-- Factorio discards stock from removed pack filters before control.lua runs.
data:extend{{
  type="bool-setting", setting_type="startup", name="rxr-prepare-labs",
  default_value=false, order="z[resonance]-a[upgrade]"
}}
