sioFightPool={
    bloodSpList={{},{},{},{},{},{},{},{},{},{}}, --血量数字
    bPoolVoList_s1={}, --技能1子弹池
    bPoolVoList_monster={}, --怪物子弹池
}

--------------------------- getMonsterVo-------------------------

function sioFightPool:getDropVo(x, y, item)
    local dVo=sioDropVo:new()
    dVo:initData(x, y, item)
    return dVo
end

--------------------------- getMonsterVo-------------------------

function sioFightPool:getMonsterVo(x, y, mid, parent, fid, rNum, isM2)
    local mVo=sioMonsterVo:new()
    mVo:initData(parent, mid, x, y, fid, rNum, isM2)
    return mVo
end

--------------------------- bloodSpList-------------------------

function sioFightPool:getBloodSpList(bloodLayer, x, y, num)
    local len = #self.bloodSpList[num+1]
    local bSp=nil
    if len < 1 then
        bSp=G_addSp(bloodLayer, ccp(x, y), "zjdmx_hp_lb"..num..".png", {anchorCcp = ccp(0, 0)})
    else
        bSp=self.bloodSpList[num+1][len]
        bSp:setVisible(true)
        bSp:setPosition(x,y)
        table.remove(self.bloodSpList[num+1], len)
    end
    return bSp
end

function sioFightPool:setBloodSpList(bSp, num)
    -- print("setBloodSpList.....", #self.bloodSpList[num+1])
    bSp:setVisible(false)
    bSp:setPosition(9999,9999)
    table.insert(self.bloodSpList[num+1], bSp)
end

--------------------------- getBVo_s1-------------------------

function sioFightPool:getBVo_s1(px, py, parent, speed, dmg, mx, my, cfg, rangeDam, sustainTime)
    -- print("getBVo_s1.....", #self.bPoolVoList_s1)
    local len = #self.bPoolVoList_s1
    local bVo
    if len < 1 then
        bVo=sioSkill1BulletVo:new(parent)
        bVo:init()
    else
        bVo = self.bPoolVoList_s1[len]
        table.remove(self.bPoolVoList_s1, len)
    end
    
    bVo:initData(px, py, mx, my, speed, dmg, cfg, rangeDam, sustainTime)

    -- bVo:initData2(px, py, rotationNum, speed, dmg)
    return bVo
end

function sioFightPool:setBVo_s1(vo)
    -- print("setBVo_s1.....", #self.bPoolVoList_s1)
    vo:hide()
    table.insert(self.bPoolVoList_s1, vo)
end

--------------------------- monsterBVo -------------------------

function sioFightPool:getBVo_monster(px, py, parent, speed, dmg, shootR, sustainTime)
    -- print("getBVo_s1.....", #self.bPoolVoList_s1)
    local len = #self.bPoolVoList_monster
    local bVo
    if len < 1 then
        bVo=sioSkill900BulletVo:new(parent)
        bVo:init()
    else
        bVo = self.bPoolVoList_monster[len]
        table.remove(self.bPoolVoList_monster, len)
    end
    
    bVo:initData(px, py, speed, dmg, shootR, sustainTime)
    return bVo
end

function sioFightPool:setBVo_monster(vo)
    -- print("setBVo_monster.....", #self.bPoolVoList_monster)
    vo:hide()
    table.insert(self.bPoolVoList_monster, vo)
end

--------------------------- dispose-------------------------

function sioFightPool:dispose()
    for k,v in pairs(self.bPoolVoList_s1) do
        v:dispose()
    end
    self.bPoolVoList_s1={}

    for k,v in pairs(self.bPoolVoList_monster) do
        v:dispose()
    end
    self.bPoolVoList_monster={}

    for k,v in pairs(self.bloodSpList) do
        for m,n in pairs(v) do
            n:removeFromParentAndCleanup(true)
            n=nil
        end
    end
    self.bloodSpList={{},{},{},{},{},{},{},{},{},{}} --血量数字
end

return sioFightPool