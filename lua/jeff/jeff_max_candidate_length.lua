--[[
-- Name: jeff_max_candidate_length.lua
-- 名稱: 過濾字數過多的候選
-- Version: 20260101
-- 參考: yuhao_hide_space_candidates.lua (朱宇浩 <dr.yuhao.zhu@outlook.com>)
---------------------------------------

介紹:
本開關開啟後,所有字數超過指定上限的候選項將被屏蔽.
注意: 這裡的"字"指 UTF-8 字元數, 標點、字母等每個字元都算一個.

配置:
schema_name/max_candidate_length  候選最大字數, 默認 2 (即過濾3字及以上)
---------------------------
--]]

local this = {}

function this.init(env)
    local config = env.engine.schema.config
    -- 默認最多 2 個字，即過濾 3 字及以上的候選
    env.max_candidate_length = config:get_int("schema_name/max_candidate_length") or 2
end

-- 計算 UTF-8 字串的字元數（而非位元組數）
local function utf8_len(s)
    local _, count = s:gsub("[^\128-\191]", "")
    return count
end

function this.func(input, env)
    local context = env.engine.context
    if not context:get_option("jeff_max_candidate_length") then
        -- 開關關閉, 原樣輸出
        for cand in input:iter() do
            yield(cand)
        end
    else
        for cand in input:iter() do
            local text = cand.text
            -- 保留標點類候選（可依需求調整/刪除）
            if cand.type == "punct" or cand.type == "macro" then
                yield(cand)
            elseif utf8_len(text) <= env.max_candidate_length then
                yield(cand)
            end
            -- 超過長度的直接丟棄
        end
    end
end

return this