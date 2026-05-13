 local BranchPackageName = 'doudizhu'
 local CardPattern = require(string.format("package/%s/module/%s_table/gamelogic_pattern",BranchPackageName, BranchPackageName))--require "gamelogic_pattern"
 local CardCommon = require(string.format("package/%s/module/%s_table/gamelogic_common",BranchPackageName, BranchPackageName))
 local CardTool = require(string.format("package/%s/module/%s_table/card_tool",BranchPackageName, BranchPackageName))
 local DdzLogic = require(string.format("package/%s/module/%s_table/ddz_logic",BranchPackageName, BranchPackageName))

-----@type CardPattern CardPattern
--local CardPattern = require "gamelogic_pattern"
--
-----@type CardCommon CardCommon
--local CardCommon = require "gamelogic_common"
--
-----@type CardTool CardTool
--local CardTool = require "card_tool"
--
-----@type DdzLogic DdzLogic
--local DdzLogic = require "ddz_logic"

---@class CardSet
local CardSet = {}

--  return instance of CardSet
function CardSet.new(cards, card_cnt)
    local o = {}
    setmetatable(o, { __index = CardSet });
    if (cards ~= nil) then
        o.cards = {}
        for i, c in ipairs(cards)
        do
            table.insert(o.cards, c)
        end
    end
    if (card_cnt == nil) then
        card_cnt = #(o.cards)
    end
    o.card_cnt = card_cnt
    return o
end

local function porc_serial_cards(card_name_stat, type, type_size, type_stat, least_repeat_cnt, straight_names, remain_names)
    local beg = 1
    if type_size >= least_repeat_cnt then
        for i = 1,type_size-1 do
            if (CardCommon.CardValue[type_stat[i]] + 1) ~= (CardCommon.CardValue[type_stat[i+1]]) then
                if i - beg + 1 >= least_repeat_cnt then
                    table.insert(straight_names, {})
                    for j = beg,i do
                       table.insert(straight_names[#straight_names], type_stat[j]) 
                    end
                else
                    for j = beg,i do
                        if card_name_stat[type_stat[j]] == type then
                            table.insert(remain_names, type_stat[j])
                        end
                    end
                end

                beg = i + 1
                if type_size - beg + 1 < least_repeat_cnt then
                    break
                end
            end
        end
    end

    if type_size - beg + 1 >= least_repeat_cnt then
        table.insert(straight_names, {}) 
        for i = beg,type_size do
            table.insert(straight_names[#straight_names], type_stat[i])
        end
    else
        for i = beg,type_size do
            if card_name_stat[type_stat[i]] == type then
                table.insert(remain_names, type_stat[i])
            end 
        end
    end 
end

local function get_tail_cards(card_type_stat, card_name_info, card_name_stat, with_cnt, with_type)
    local tail_cards = {}
    local tail_type

    local function sort_name(name1, name2)
        return CardCommon.CardValue[name1] < CardCommon.CardValue[name2]
    end

    local straight_cards = {} -- 顺子(多个顺子时从小到大排序)
    local remain_single_cards = {} -- 顺子中多余的单牌和不成牌型的单牌(从小到大排序)
    local remain_pair_cards = {} -- 顺子中多余的对子，非连对对子，连对对子(从小到大排序)
    
    local single_type_stat = card_type_stat[CardCommon.danpai]
    if #single_type_stat > 0 then
        porc_serial_cards(card_name_stat, CardCommon.danpai, #single_type_stat, single_type_stat, 5, straight_cards, remain_single_cards) 
    end

    local used_pair_cards = {}
    for i,cards in ipairs(straight_cards) do
        for _,name in ipairs(cards) do
            if card_name_stat[name] == 2 then
                used_pair_cards[name] = {index = i, count = 1}
                table.insert(remain_single_cards, name)
            elseif card_name_stat[name] == 3 then
                used_pair_cards[name] = {index = i, count = 2}
                table.insert(remain_pair_cards, name) -- 顺子中多余的对子
            end
        end
    end

    local pair_type_stat = {}
    for _,name in ipairs(card_type_stat[CardCommon.duizi]) do
        if not used_pair_cards[name] and card_name_stat[name] == 2 then
            table.insert(pair_type_stat, name)
        end
    end

    local straight_pair_cards = {}
    local plain_pair_cards = {}
    if #pair_type_stat > 0 then
        porc_serial_cards(card_name_stat, CardCommon.duizi, #pair_type_stat, pair_type_stat, 2, straight_pair_cards, plain_pair_cards)
    end
    for _,name in ipairs(plain_pair_cards) do
        table.insert(remain_pair_cards, name)
    end
    table.sort(remain_pair_cards, sort_name)
    for _,pair_names in ipairs(straight_pair_cards) do
        for _,name in ipairs(pair_names) do
            table.insert(remain_pair_cards, name)
        end
    end

    local remain_three_cards = {}
    for _,name in ipairs(card_type_stat[CardCommon.sandaiyi]) do
        if not used_pair_cards[name] and card_name_stat[name] == 3 then
            table.insert(remain_three_cards, name)
        end
    end

    if with_type == CardCommon.danpai then
        tail_type = CardCommon.danpai
        table.sort(remain_single_cards, sort_name)
        for _,name in ipairs(remain_single_cards) do
            table.insert(tail_cards, card_name_info[name][1])
            if #tail_cards >= with_cnt then
                break
            end
        end

        if #tail_cards < with_cnt then -- 从对子中凑单张
            for _,name in ipairs(remain_pair_cards) do
                if #tail_cards >= with_cnt then
                    break
                end

                table.insert(tail_cards, card_name_info[name][1])
                if #tail_cards < with_cnt then
                    table.insert(tail_cards, card_name_info[name][2]) 
                end
            end
        end

        if #tail_cards < with_cnt then -- 从三张中凑单张
            for _,name in ipairs(remain_three_cards) do
                if #tail_cards >= with_cnt then
                    break
                end
                
                table.insert(tail_cards, card_name_info[name][1])
                if #tail_cards < with_cnt then
                    table.insert(tail_cards, card_name_info[name][2])
                    if #tail_cards < with_cnt then
                        table.insert(tail_cards, card_name_info[name][3]) 
                    end
                end 
            end
        end

        if #tail_cards < with_cnt then -- 从顺子中凑单张
           for _,staight_names in ipairs(straight_cards) do
                for _,name in ipairs(staight_names) do
                    table.insert(tail_cards, card_name_info[name][#card_name_info[name]])
                    if #tail_cards >= with_cnt then
                        break
                    end
                end

                if #tail_cards >= with_cnt then
                    break
                end
           end
        end
    elseif with_type == CardCommon.duizi then
        tail_type = CardCommon.duizi
        for _,name in ipairs(remain_pair_cards) do
            if #tail_cards >= with_cnt*2 then
                break
            end

            table.insert(tail_cards, card_name_info[name][1])
            table.insert(tail_cards, card_name_info[name][2]) 
        end

        if #tail_cards < with_cnt*2 then -- 从三张中凑对子
            for _,name in ipairs(remain_three_cards) do
                if #tail_cards >= with_cnt*2 then
                    break
                end
                
                table.insert(tail_cards, card_name_info[name][1])
                table.insert(tail_cards, card_name_info[name][2])
            end
        end 
    end

    return tail_cards, tail_type
end

-- 处理3张或飞机带牌
function CardSet:proc_sanzhang_tail_cards(hint_pattern, comp_pattern, all_cards)
    local with_cnt = hint_pattern.card_cnt / 3
    local with_type

    if comp_pattern then
        if comp_pattern.type == CardCommon.sandaiyi and comp_pattern.card_cnt == 3 then
            return
        end

        if comp_pattern.type == CardCommon.feiji then
            if with_cnt*3 == comp_pattern.card_cnt then
                return
            end
        end
    end

    assert(hint_pattern.type == CardCommon.sandaiyi or hint_pattern.type == CardCommon.feiji, "只处理3张或飞机的带牌")
    if comp_pattern then
        if comp_pattern.type == CardCommon.sandaiyi then
            assert(comp_pattern.card_cnt == 5 or comp_pattern.card_cnt == 4, "只处理3带1对或三带单张的带牌")
            with_type = (comp_pattern.card_cnt == 5) and CardCommon.duizi or CardCommon.danpai
        else
            assert(comp_pattern.card_cnt > with_cnt*3, "没有牌给飞机当翅膀了")
            local tail_cards_cnt = comp_pattern.card_cnt - with_cnt*3
            with_type = tail_cards_cnt/with_cnt
            assert(tail_cards_cnt%with_cnt == 0 and (with_type == CardCommon.danpai or with_type == CardCommon.duizi))    
        end
    else
        with_type = CardCommon.danpai
    end

    local rest_cards = {}
    local used_cards = {}

    for _,card in ipairs(hint_pattern.cards) do
        if not used_cards[card] then
            used_cards[card] = true
        end
    end

    for _,card in ipairs(all_cards) do
        if not used_cards[card] then
            table.insert(rest_cards, card)
        end
    end
    
    table.sort(rest_cards)
    if #rest_cards >= 2 then -- 去掉剩余牌中的火箭
        if CardCommon.ResolveCardIdx(rest_cards[#rest_cards]).name == CardCommon.card_big_king and
            CardCommon.ResolveCardIdx(rest_cards[#rest_cards - 1]).name == CardCommon.card_small_king then
               table.remove(rest_cards, #rest_cards) 
               table.remove(rest_cards, #rest_cards) 
        end
    end

    if #rest_cards >= with_cnt*with_type then
        local rest_card_type_stat, rest_card_name_info, rest_card_name_stat = CardCommon.InitParse(rest_cards)
        local tail_cards, tail_type = get_tail_cards(rest_card_type_stat, rest_card_name_info, rest_card_name_stat, with_cnt, with_type)
        if tail_type and #tail_cards/tail_type == with_cnt then
            for _,card in ipairs(tail_cards) do
                table.insert(hint_pattern.cards, card)
            end

            hint_pattern.card_cnt = hint_pattern.card_cnt + #tail_cards
            if hint_pattern.type == CardCommon.sandaiyi then
                hint_pattern:parseDispType() 
            end
        end
    end
end

---@return 出牌提示
function CardSet:hintIterator(pattern, cards)
    local firstout = true  --是否先手
    local outcard = {}
    local handcard = cards or self.cards
    if pattern ~= nil then
        firstout = false
        outcard = pattern.cards
    end
    local tishi, discard_now = DdzLogic.hintIterator(handcard, outcard, firstout)
    local pattern_set = {}
    for i, j in ipairs(tishi) do
        local pattern_tmp = CardPattern.new(j)
        if pattern_tmp.type == CardCommon.sandaiyi or pattern_tmp.type == CardCommon.feiji then
            self:proc_sanzhang_tail_cards(pattern_tmp, pattern, handcard)
        end

        table.insert(pattern_set, pattern_tmp);
    end
    local index = 0
    if #pattern_set == 0 then
        return nil, #pattern_set, discard_now, pattern_set
    else
        return function()
            index = index % (#pattern_set) + 1
            return pattern_set[index]
        end, (#pattern_set), discard_now, pattern_set
    end
end

---@return 选牌提示
---@param cards table 选中的牌
---@param pattern 其它玩家出的牌的pattern
function CardSet:choose_hintIterator(cards, pattern)
    local _,_,_,pattern_set = self:hintIterator(pattern, cards)
    
    if #pattern_set > 0 then
        table.sort(pattern_set, function(pattern1, pattern2) -- 按张数从多到少排序
            return pattern1.card_cnt > pattern2.card_cnt
        end)

        local max_cnt = pattern_set[1].card_cnt
        local set = {}
        for _,pattern in ipairs(pattern_set) do -- 只留下张数最多的pattern
            if pattern.card_cnt == max_cnt then
                table.insert(set, pattern)
            end
        end

        pattern_set = set
        table.sort(pattern_set, function(pattern1, pattern2) -- 根据提示优先级排序
           return CardCommon.tishi[pattern1.type] > CardCommon.tishi[pattern2.type]
        end)

        return pattern_set[1]
    else -- 选中的牌中没有符合条件的牌型，则选什么弹什么
        return {
            cards = cards,
            card_cnt = #cards,
            type = CardCommon.unknown,
        }
    end 

    --[[local tishi = DdzLogic.hintIterator(cards, {}, true)
    local max_cnt = 0
    local pattern_set = {}
    for i, j in ipairs(tishi) do
        if #j > max_cnt then
            max_cnt = #j
        end
    end
    for i, j in ipairs(tishi) do
        local tem_pattern_set = CardPattern.new(j)
        if tem_pattern_set.card_cnt == max_cnt then
            table.insert(pattern_set, tem_pattern_set)
        end
    end
    local num = 0
    local shunxu = 0
    for i, p in ipairs(pattern_set) do
        local tishiidx = CardCommon.tishi[p.type]
        if tishiidx > shunxu then
            shunxu = tishiidx
            num = i
        end
    end
    return pattern_set[num]--]]
end


--添加一张牌到牌列表
local doAddOneCard = function(result, name, color, cards_removed)
    local card_idx = 0
    local remove_flag = false;
    card_idx = CardCommon.FormatCardIndex(name, color)
    for _, c in ipairs(cards_removed) do
        if (c == card_idx) then
            remove_flag = true
            break
        end
    end
    if not remove_flag then
        table.insert(result, card_idx)
    end
end
--洗牌
function CardSet.shuffle(cards_removed, randomseed)
    --math.randomseed(tostring(os.time()):reverse():sub(1, 6))
    local card_names = CardCommon.GenerateRandomSequence(CardCommon.max_normal_card_name);
    local colors = { CardCommon.color_black_heart, CardCommon.color_red_heart, CardCommon.color_plum, CardCommon.color_square };
    local cards = {}

    for idx = 1, CardCommon.max_normal_card_name do
        local color_idx = CardCommon.GenerateRandomSequence(4)
        for i = 1, 4 do
            doAddOneCard(cards, card_names[idx], colors[color_idx[i]], cards_removed)
        end
    end
    doAddOneCard(cards, CardCommon.card_small_king, CardCommon.color_black_heart, cards_removed)
    doAddOneCard(cards, CardCommon.card_big_king, CardCommon.color_black_heart, cards_removed)
    local cards_return_idx = CardCommon.GenerateRandomSequence(#cards);
    local cards_return = {}
    for _, v in ipairs(cards_return_idx) do
        table.insert(cards_return, cards[v])
    end
    return cards_return
end




--发牌
function CardSet.deal(cards, player_cnt)
    assert(cards)
    local max_cnt = #cards
    local offset = 1
    assert(max_cnt % player_cnt == 0)
    local player_cards = { {}, {}, {} }

    while (offset < max_cnt - 3 ) do
        for i = 1, player_cnt do
            table.insert(player_cards[i], cards[offset + i - 1])
        end
        offset = offset + player_cnt
    end
    local use_card = CardTool.TableAdd(player_cards, 3)
    local sur_card = CardTool.TableSubtract(cards, use_card)
    local cardset = {};
    for i = 1, player_cnt do
        table.insert(cardset, CardSet.new(player_cards[i]))
    end
    return cardset, sur_card;
end
function CardSet:find(card)
    for _, c in ipairs(self.cards) do
        if c == card then
            return true;
        end
    end
    return false;
end

--出牌过牌
function CardSet:discard(card_pattern_object)
    local cnt = #(self.cards)
    local cards = {};
    cards = CardCommon.Combine(cards, self.cards);
    cnt = #(cards)
    for _, c in pairs(card_pattern_object.cards) do
        for idx, card in ipairs(cards) do
            if (c == card) then
                table.remove(cards, idx)
                break
            end
        end
    end
    local new_cnt = #cards;
    if new_cnt == cnt - card_pattern_object.card_cnt then
        self.card_cnt = new_cnt;
        self.cards = cards;
        return new_cnt, true;
    else
        return cnt, false;
    end;
end

---@function 添加底牌到手牌中
---@param cards table
function CardSet:add_dicard(cards)
    local new_cards = CardTool.two_table_add(cards, self.cards)
    self.cards = new_cards
    self.card_cnt = #new_cards
end

function CardSet:count(card)
    local cnt = 0;
    for _, c in ipairs(self.cards) do
        if (c == card) then
            cnt = cnt + 1;
        end
    end
    return cnt;
end

return CardSet						
						
						