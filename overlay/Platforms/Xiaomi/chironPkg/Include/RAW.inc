# RawFiles 是 OnePlus 5 的（SecParti.cfg / tracer_event.cfg / QcomChargerCfg.cfg / BATTERY.PROVISION）。
  # chiron 目前没有对应的原始配置：这几项在 MIX 2 上要么不被读取，要么读到的值不适合，
  # 所以先不注入，留空比注入错的更安全。需要时把 chiron 的原始文件放进
  # Binaries/chiron/RawFiles 并在这里加回四段 FILE FREEFORM。