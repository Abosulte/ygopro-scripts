-- =====================================================================
--  c99999999.lua — 408 环境规则卡（禁用额外怪兽区）
-- =====================================================================
--  408 环境没有额外怪兽区域。
--
--  【为什么需要这张"卡"】
--  ygopro-core 的 duel::duel() 构造顺序：
--      lua = new interpreter(this, false);   // ← constant/utility/procedure.lua 在这里 dofile
--      game_field = new field(this);          // ← field 还没建好
--  因此在 constant.lua 等三个基础脚本里调用 Effect.GlobalEffect() 会段错误
--  （game_field 仍是空指针）。ocgcore 也不会自动加载 special.lua。
--
--  而卡牌脚本走的是 duel::new_card() -> lua->register_card() -> load_card_script()，
--  这条路径发生在 game_field 构造完成之后，是唯一能安全注册全局场地效果的时机。
--
--  【本卡密 99999999 不在 cards.cdb 中】，不会与 408 卡池冲突；
--  galatea_env.py 会在每局 reset 时把它注入双方牌库，使其脚本被加载一次。
--  脚本本身不产生任何卡片效果，只注册下面这条规则。
--
--  【0x600060 编码依据】ygopro-core field::refresh_location_info_instant()：
--      player[0].disabled_location |= value & 0x1f7f;
--      player[1].disabled_location |= (value >> 16) & 0x1f7f;
--  低 16 位 = 玩家0 掩码，高 16 位 = 玩家1 掩码。
--  掩码 bit0-4 = MZONE seq0-4（主要怪兽区），bit5-6 = MZONE seq5-6（额外怪兽区）。
--  0x600060 => 双方各禁用 bit5|bit6 => 双方额外怪兽区均不可用，主要怪兽区不受影响。
-- =====================================================================

local e1 = Effect.GlobalEffect()
e1:SetType(EFFECT_TYPE_FIELD)
e1:SetCode(EFFECT_DISABLE_FIELD)
e1:SetValue(0x600060)
Duel.RegisterEffect(e1, 0)
