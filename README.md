flowchart TD
    A["连接<br/>CaptureAsync + Locate + ReadWeb16"] --> A1{"质量门<br/>Uncertain>60 或 Problem?"}
    A1 -- 是 --> A2["拒绝，提示校正"]
    A1 -- 否 --> A3["JieqiPoolReconciliation.Choose<br/>沿用活动池 / 按棋盘重建"]
    A3 --> A4["ConnectAsync<br/>LoadFen + BoardObservation.Read<br/>new Tracker + ResetObservation"]
    A4 --> B["RunAsync<br/>Phase=Observing"]
    B --> C["StepAsync"]

    C --> C1["① CaptureAsync"]
    C1 --> C2{"尺寸/倍率变化?"}
    C2 -- 是 --> P1["Paused 请重新定位"]
    C2 -- 否 --> C3["② 90格采样<br/>24×24×3 圆盘补丁"]
    C3 --> C4["③ UpdateStartMarker<br/>白心+圆环 径向剖面"]
    C4 --> C5["MarkerHint<br/>Stable 且未消费 且非上步起点"]
    C5 --> D["④ ObserveAsync"]

    D --> D1["tracker.Match(startFilter=hint)"]
    D1 --> D2{"识别?"}
    D2 -- 否且 hint 存在 --> D3["Match() 全盘重试"]
    D2 -- 是 --> D4{"Moves==0?"}
    D3 --> D4
    D4 -- 是 --> N1["NoChange"]
    D4 -- 否 --> E["两帧确认<br/>AffectedCellsSettled + 间隔"]

    D2 -- 否 --> F["RecognizeAsync"]
    F --> F1["ReadObservationAsync<br/>Web16 每帧缓存"]
    F1 --> F2["MatchWithMarker<br/>带 hint 失败则全盘"]
    F2 --> F3{"未决格 1..2?"}
    F3 -- 否 --> N2["Pending"]
    F3 -- 是 --> F4["PlanUnresolved 逐线<br/>RuleExplained / NeedsEvidence"]
    F4 --> F5["ReadGlyphAsync<br/>33 变体单字 OCR"]
    F5 --> F6["Fuse<br/>logit(model)+logit(ocr)-logit(1/16)"]
    F6 --> F7["WithPiece 写回<br/>MatchRecognizedPosition 整盘复核"]
    F7 --> F8{"多条线最终着法一致?"}
    F8 -- 否 --> N2
    F8 -- 是 --> E

    E --> E1{"确认?"}
    E1 -- 否 --> N2["Pending"]
    E1 -- 是 --> G["Commit<br/>TryMove 扣池 + 校验 + Accept"]
    G --> G1["_lastCommittedOrigin / _consumedMarker 更新"]
    G1 --> B

    N2 --> H{"等待超限?<br/>3s/5s/30s"}
    H -- 是 --> P2["Paused + 诊断包"]
    H -- 否 --> C

    N1 --> I{"有待确认着法?"}
    I -- 是 --> I1["TryCompleteSubmissionAsync<br/>选中证据 → 只补终点<br/>无证据 → 验证后整步重发"]
    I1 --> I2{"超 20s?"}
    I2 -- 是 --> P3["Paused 避免重复点击"]
    I2 -- 否 --> C
    I -- 否 --> J{"终局?"}
    J -- 是 --> K["Finished"]
    J -- 否 --> L{"轮到接管方?"}
    L -- 否 --> C
    L -- 是 --> M["引擎 SearchAsync<br/>startFen + moveTokens"]

    M --> M1{"bestmove 有效?"}
    M1 -- 0000 --> K
    M1 -- 不符 --> P4["Paused 引擎着法与局面不符"]
    M1 -- 是 --> N["发送前四道闸"]

    N --> N3["闸1 画面稳定"]
    N3 --> N4["闸2 提交后静置 ≥2帧 且 ≥700ms"]
    N4 --> N5["闸3 独立读盘 Moves==0"]
    N5 --> N6["闸4 棋盘坐标 → 窗口坐标"]
    N6 --> O["MoveAsync<br/>点起点 → 180ms → 点终点"]
    O --> O1{"输入未开始被拒?"}
    O1 -- 是 --> O2["验证后整步重发 1 次"]
    O1 -- 否 --> O3["记账 _pendingBaseMove"]
    O2 --> O3
    O3 --> C
