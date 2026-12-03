sioSelectSkillVoApi={}
function sioSelectSkillVoApi:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

-- 从poolTb里随机一个技能， hasTb玩家拥有的技能，extb需要排除的技能
function sioSelectSkillVoApi:getRandomSkillCfg(poolTb, extb, getNum)
    local playerVo=sioFightVoApi:getPlayerVo()
    local hasTb = playerVo:getCurSkillList()
    local cfg=sioFightVoApi:getCfg()
    poolTb = G_clone(poolTb)
    extb = extb or {}
    --G_dayin(poolTb)
    --G_dayin(extb)
    --print("get.....", getNum)
    local len = #poolTb
    for k1=len,1,-1 do
        local v1 = poolTb[k1]
        -- 剔除满级技能
        for k2,v2 in pairs(hasTb) do
            local hasCfg = cfg.skillList[v2.sid]
            if v1.sType==hasCfg.sType and hasCfg.level == hasCfg.limit then
                table.remove(poolTb, k1, 1)
            end
        end
    end
    local len = #poolTb
    for k1=len,1,-1 do
        -- 剔除已有技能
        local v1= poolTb[k1]
        for k3,v3 in pairs(extb) do
            -- print("remove....", k1, v1.sType==v3.sType)
            if v1.sType==v3.sType then
                table.remove(poolTb, k1, 1)
            end
        end
    end
    -- G_dayin(poolTb)
    local idTb = G_getRandomNumTb(1, #poolTb, math.min(getNum, #poolTb))
    local skillCfgTb = {}
    for k,v in pairs(idTb) do
        table.insert(skillCfgTb, poolTb[v])
    end
    -- print("get2....")
    -- G_dayin(idTb)
    -- G_dayin(skillCfgTb)
    return skillCfgTb
end

-- 给技能选择面板筛选出可供升级的技能
function sioSelectSkillVoApi:getSelectSkillList()
    local playerVo=sioFightVoApi:getPlayerVo()
    local chapterVo=sioFightVoApi:getChapterVo()
    local cfg=sioFightVoApi:getCfg()
    local hasSkillTb=playerVo:getCurSkillList()

    -- todo
    local allSkillPool1 = {} --武器卡
    for k,v in pairs(cfg.selectSkillList[1]) do
        table.insert(allSkillPool1, cfg.skillList[v])
    end
    local allSkillPool2 = {} --辅助卡
    for k,v in pairs(cfg.selectSkillList[2]) do
        table.insert(allSkillPool2, cfg.skillList[v])
    end
    local sVoTb1,sVoTb2 = playerVo:getSkillTb()
    local playerAllSkillTb = playerVo:getCurSkillList()
    local spaceNum1 = 4-#sVoTb1 --武器卡空位
    local spaceNum2 = 4-#sVoTb2 --辅助卡空位
    local curSkillLv = chapterVo.playerLv or 0--当前等级（boss获取的不增加等级）
    local qxNum =  cfg.cardLimit
    local qz1 = playerVo.cacheTb.scq and cfg.scq--当前武器卡权重，得存起来
    local qz2 = playerVo.cacheTb.fcq and cfg.fcq--当前辅助卡权重，得存起来
    local lxNum = playerVo.cacheTb.lxNum--连续升级次数，得存起来
    local getSkillTb = {}
    -- print("dsfdsfds......", lxNum)

    local playerSkillCfgTb1 = {}
    for k,v in pairs(sVoTb1) do
        -- print("a1....", v.sid)
        table.insert(playerSkillCfgTb1, v.cfg)
    end
    local playerSkillCfgTb2 = {}
    for k,v in pairs(sVoTb2) do
        -- print("a2....", v.sid)
        table.insert(playerSkillCfgTb2, v.cfg)
    end
    local playerSkillCfgTb = {}
    for k,v in pairs(playerAllSkillTb) do
        -- print("a3....", v.sid)
        table.insert(playerSkillCfgTb, v.cfg)
    end
    -- G_dayin(playerSkillCfgTb1)
    -- G_dayin(playerSkillCfgTb2)
    -- G_dayin(playerSkillIdTb)

    -- print("c......", spaceNum1, spaceNum2, lxNum, curSkillLv, qxNum)

    --若武器卡/辅助卡中，任意一种卡牌的空位＞0，且连续3轮玩家均选择升级卡牌，则下一轮必定均为全新卡牌。种类根据空位随机选择
    if (spaceNum1>0 or spaceNum2>0) and lxNum>3 then
        local allSkillTb = {}
        if spaceNum1>0 then
            for k,v in pairs(allSkillPool1) do
                table.insert(allSkillTb, v)
            end
        end
        if spaceNum2>0 then
            for k,v in pairs(allSkillPool2) do
                table.insert(allSkillTb, v)
            end
        end
        getSkillTb = self:getRandomSkillCfg(allSkillTb, playerSkillCfgTb, 3)
    else
        --前qxNum轮只随机新武器卡
        if curSkillLv<=qxNum then
            getSkillTb = self:getRandomSkillCfg(allSkillPool1, playerSkillCfgTb1, 3)
            -- print("getskill1...", curSkillLv, qxNum)
            -- G_dayin(getSkillTb)
        elseif curSkillLv==qxNum+1 then
            -- x+1随两新一旧武器卡
            getSkillTb = self:getRandomSkillCfg(allSkillPool1, playerSkillCfgTb1, 2)
            local skillCfgTb = self:getRandomSkillCfg(playerSkillCfgTb1, nil, 1)
            -- G_dayin(skillCfgTb)
            -- print("getskill2...", curSkillLv, qxNum)
            -- G_dayin(getSkillTb)
            table.insert(getSkillTb, skillCfgTb[1])
        elseif spaceNum1>0 then
            -- 当武器卡空位＞0时，每轮随机2张武器卡，1张辅助卡，至少保证有1张新武器卡，1张新辅助卡
            local skillCfgTb1 = self:getRandomSkillCfg(allSkillPool1, playerSkillCfgTb1, 1)
            for k,v in pairs(skillCfgTb1) do
                table.insert(getSkillTb, v)
            end
            local skillCfgTb2 = self:getRandomSkillCfg(allSkillPool1, skillCfgTb1, 1)
            for k,v in pairs(skillCfgTb2) do
                table.insert(getSkillTb, v)
            end
            local skillCfgTb3
            if spaceNum2>0 then
                skillCfgTb3 = self:getRandomSkillCfg(allSkillPool2, playerSkillCfgTb2, 1)
            else
                skillCfgTb3 = self:getRandomSkillCfg(playerSkillCfgTb2, nil, 1)
            end
            for k,v in pairs(skillCfgTb3) do
                table.insert(getSkillTb, v)
            end
            -- print("getskill3...", spaceNum1)
            -- G_dayin(getSkillTb)
        elseif spaceNum2>0 then
            -- 当武器卡空位=0，但辅助卡空位＞0时，每轮随机1张武器卡，2张辅助卡，至少保证有1张新辅助卡
            local skillCfgTb1 = self:getRandomSkillCfg(allSkillPool2, playerSkillCfgTb2, 1)
            for k,v in pairs(skillCfgTb1) do
                table.insert(getSkillTb, v)
            end
            local skillCfgTb2 = self:getRandomSkillCfg(allSkillPool2, skillCfgTb1, 1)
            for k,v in pairs(skillCfgTb2) do
                table.insert(getSkillTb, v)
            end
            local skillCfgTb3 = self:getRandomSkillCfg(playerSkillCfgTb1, nil, 1) --没有武器空位了，必然是旧武器技能
            for k,v in pairs(skillCfgTb3) do
                table.insert(getSkillTb, v)
            end
            -- print("getskill4...", spaceNum2)
            -- G_dayin(getSkillTb)
        else
            -- 当武器卡空位=辅助卡空位=0时，在已持有卡牌中等权重抽取。当已抽取1张卡牌时，下一张抽取另一种卡牌的权重将提升，抽中后重置
            for i=1,3 do
                local skillCfgTb
                local randomNum = math.random(1, qz1+qz2)
                if randomNum<qz1 then
                    skillCfgTb = self:getRandomSkillCfg(playerSkillCfgTb1, getSkillTb, 1)
                else
                    skillCfgTb = self:getRandomSkillCfg(playerSkillCfgTb2, getSkillTb, 1)
                end
                for k,v in pairs(skillCfgTb) do
                    table.insert(getSkillTb, v)
                end
            end
            -- print("getskill5...", qz1, qz2)
            -- G_dayin(getSkillTb)
        end
    end
    -- 兜底，以上都不满足时，随机补足3个
    for i=#getSkillTb+1,3 do
        -- print("f...", i, #getSkillTb)
        local allTb = spaceNum1>0 and allSkillPool1 or playerSkillCfgTb1 --武器有空位找所有卡牌，没有空位找旧卡牌
        local tb2 = spaceNum2>0 and allSkillPool2 or playerSkillCfgTb2
        for k,v in pairs(tb2) do
            table.insert(allTb, v)
        end
        local skillCfgTb = self:getRandomSkillCfg(allTb, getSkillTb, 3-#getSkillTb)
        for k,v in pairs(skillCfgTb) do
            table.insert(getSkillTb, v)
        end
    end
    -- 如果有跟玩家相同的技能id，给变成要升级的技能id
    for k1,v1 in pairs(getSkillTb) do
        for k2,v2 in pairs(playerSkillCfgTb) do
            if v1.sType==v2.sType and v2.nextLevel then
                -- print("相同技能", v1.nextLevel, v2.nextLevel)
                getSkillTb[k1]=cfg.skillList[v2.nextLevel]
            end
        end
    end
    -- print("getskill6...")
    -- G_dayin(getSkillTb)
    return getSkillTb
end

function sioSelectSkillVoApi:getSelectBossSkillList()
    local playerVo=sioFightVoApi:getPlayerVo()
    local chapterVo=sioFightVoApi:getChapterVo()
    local cfg=sioFightVoApi:getCfg()
    local hasSkillTb=playerVo:getCurSkillList()

    local getSkillTb = {}
    local playerSkillCfgTb = {}

    for k,v in pairs(hasSkillTb) do
        local cfg = G_clone(v.cfg)
        cfg.getNum = cfg.limit - cfg.level
        table.insert(playerSkillCfgTb, cfg)
    end

    local maxNum = 0 --当前最大获取的技能数
    for i=1,16 do
        -- 随出来一个技能
        local skillCfgTb = self:getRandomSkillCfg(playerSkillCfgTb, nil, 1)
        if skillCfgTb[1] then
            for k,v in pairs(skillCfgTb) do
                table.insert(getSkillTb, skillCfgTb[1])
            end

            -- 从玩家有的技能里找到随机的技能，如果获取后满级了，删除从随机池里删除该技能后继续随机
            for k,v in pairs(playerSkillCfgTb) do
                if skillCfgTb[1].sType==v.sType then
                    v.getNum = v.getNum-1
                    if v.getNum<1 then
                        table.remove(playerSkillCfgTb, k, 1)
                    end
                end
            end
        elseif #getSkillTb>0 then
            if maxNum==0 then
                maxNum = #getSkillTb
            end
            -- 如果随机不出来了，从已经随机的里面找一个补上
            local vo = G_clone(getSkillTb[math.random(1, #getSkillTb)])
            table.insert(getSkillTb, vo)        
        end
    end
    if #getSkillTb>0  and maxNum==0 then
        maxNum = #getSkillTb
    end
    -- print("fjlsafjldsjflds...", maxNum)
    -- G_dayin(getSkillTb)
    return getSkillTb,maxNum
end