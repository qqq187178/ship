-- 花花僵尸 游戏voapi
local killTruckMath = G_requireLua("game/gamemodel/killTruck/killTruckMath")
local tank = G_requireLua("game/gamemodel/killTruck/tank")

killTruckVoApi = {
    tankgrids = {},
    enemygrids = {},
    tmpTank = nil,
    fireFlagTb = {}, --检测指定列是否可以开火
    fn = 0, --游戏进行到的层数
    rid = 0, --回合数
    kn = 0, --击杀敌人的个数
    en = 0, --当前敌人数量
    fAreaId = 0, --当前所在随机区域
    fMaxAreaId = 0,
    bFloorInfo = {}, --按照规则提前生成的敌人和弹药的信息
    bFloorCfg = nil,
    opLog = {}, --玩家操作日志，用于前后台结算校验
}

function killTruckVoApi:getCfg()
    return self.bFloorCfg
end

function killTruckVoApi:setCfg(bFloorCfg)
    self.bFloorCfg = bFloorCfg
    self.fMaxAreaId = #self.bFloorCfg
end

function killTruckVoApi:getTanks()
    return self.tankgrids
end

function killTruckVoApi:bornTank(kind)
    local atank = self:getTank(0, 0)
    if atank then
        atank.kind = kind
        atank.row = 0
        atank.col = 0
    else
        atank = tank:create(kind, 0, 0)
    end
    self:setTank(atank, 0, 0)
end

--检测是否交换或者合成
function killTruckVoApi:updateTankGrids(src, dst)
    local status = self:checkTankGrids(src, dst)
    if status == 1 then
        self:compound(src, dst)
    elseif status == 2 then
        self:swap(src, dst)
    elseif status == 3 then
        self:move(src, dst)
    end
end

--是否可以合成
--1：合成，2：交换，3：移动到目标位置
function killTruckVoApi:checkTankGrids(src, dst)
    local srcTank, dstTank

    if self.tankgrids[src.row] and self.tankgrids[src.row][src.col] then
        srcTank = self.tankgrids[src.row][src.col]
    end
    if self.tankgrids[dst.row] and self.tankgrids[dst.row][dst.col] then
        dstTank = self.tankgrids[dst.row][dst.col]
    end
    if srcTank and dstTank then
        if srcTank.kind == dstTank.kind then
            if dst.row > 0 and dst.col > 0 then --网格内坦克不能跟出生地坦克合成
                return 1
            end
        else
            return 2
        end
    elseif not dstTank then
        return 3
    end

    return 0
end

--合成坦克
function killTruckVoApi:compound(src, dst)
    self.tankgrids[dst.row][dst.col].kind = self.tankgrids[dst.row][dst.col].kind + 1
    self.tankgrids[src.row][src.col]:destroy() --合成后销毁源格子
    self.tankgrids[src.row][src.col] = nil

    acHhjsVoApi:updateSyncData(nil, self.tankgrids[dst.row][dst.col])
end

--交换坦克
function killTruckVoApi:swap(src, dst)
    self.tmpTank = G_clone(self.tankgrids[dst.row][dst.col])

    self.tankgrids[dst.row][dst.col] = self.tankgrids[src.row][src.col]
    self.tankgrids[src.row][src.col] = self.tmpTank

    self.tankgrids[src.row][src.col].row = src.row
    self.tankgrids[src.row][src.col].col = src.col
    self.tankgrids[dst.row][dst.col].row = dst.row
    self.tankgrids[dst.row][dst.col].col = dst.col

    self.tmpTank = nil
end

function killTruckVoApi:move(src, dst)
    self:setTank(self.tankgrids[src.row][src.col], dst.row, dst.col)
    self.tankgrids[dst.row][dst.col].row = dst.row
    self.tankgrids[dst.row][dst.col].col = dst.col

    self.tankgrids[src.row][src.col] = nil --移动后清除格子
end

function killTruckVoApi:isGridSame(src, dst)
    if src and dst and src.row == dst.row and src.col == dst.col then
        return true
    end
    return false
end

function killTruckVoApi:setTank(tank, row, col)
    if not self.tankgrids[row] then
        self.tankgrids[row] = {}
    end
    self.tankgrids[row][col] = tank
end

function killTruckVoApi:getTank(row, col)
    if self.tankgrids[row] and self.tankgrids[row][col] then
        return self.tankgrids[row][col]
    end
    return nil
end

--获取最大伤害的坦克
function killTruckVoApi:getTankMaxDmgKind()
    local maxkind = 0
    for m, rgrids in pairs(self.tankgrids) do
        for n, gtank in pairs(rgrids) do
            if gtank.kind > maxkind and m ~= 0 and n ~= 0 then
                maxkind = gtank.kind
            end
        end
    end
    return maxkind
end

function killTruckVoApi:setTanksToMaxDmg()
    local maxkind = self:getTankMaxDmgKind()

    self.tankkinds = {}

    for m, rgrids in pairs(self.tankgrids) do
        for n, gtank in pairs(rgrids) do
            if m ~= 0 and n ~= 0 then
                if not self.tankkinds[m] then
                    self.tankkinds[m] = {}
                end
                self.tankkinds[m][n] = gtank.kind
                if self.tankgrids[m] and self.tankgrids[m][n] then
                    self.tankgrids[m][n].kind = maxkind
                end
            end
        end
    end
end

function killTruckVoApi:revertTanks()
    if not self.tankkinds or not next(self.tankkinds) then
        do return end
    end
    for m, rgrids in pairs(self.tankgrids) do
        for n, gtank in pairs(rgrids) do
            if self.tankgrids[m] and self.tankgrids[m][n] and self.tankkinds[m] and self.tankkinds[m][n] and m ~= 0 and n ~= 0 then
                self.tankgrids[m][n].kind = self.tankkinds[m][n]
            end
        end
    end
    self.tankkinds = nil
    self.tankkinds = {}
end

function killTruckVoApi:getBornEnemys()
    if not self.bFloorInfo.area or self.fn > self.bFloorInfo.area[2] then
        self:refreshEnemyPool()
    end

    local fid = string.format("f%d", self.fn)
    --如果当前网格中已经没有敌人，并且指定层没有随机到敌人，则需要特殊处理
    if self.en <= 0 and ((not self.bFloorInfo[fid]) or (not self.bFloorInfo[fid].e)) then
        if self.fn < self.bFloorCfg[self.fAreaId + 1].fr[2] then
            for k = self.fn + 1, self.bFloorCfg[self.fAreaId + 1].fr[2] do
                local tmfid = string.format("f%d", k)
                if self.bFloorInfo[tmfid] and self.bFloorInfo[tmfid].e then --跟下一层有敌人的数据交换
                    local tm = self.bFloorInfo[fid]
                    self.bFloorInfo[fid] = self.bFloorInfo[tmfid]
                    self.bFloorInfo[tmfid] = tm
                    do break end
                end
            end
        end
    end

    local enemys = G_clone(self.bFloorInfo[fid])

    self.bFloorInfo[fid] = nil

    return enemys
end

function killTruckVoApi:refreshFloorInfo(areaId)
    local cfg = self.bFloorCfg[areaId]

    --设置随机数种子
    math.randomseed(string.sub(string.reverse(tostring(os.time())), 1, 7))

    local en1, en2, an = 0, 0, 0 --en1 生成的单列敌人个数，en2 生成的双列敌人个数，an 生成的弹药个数
    local aw = 0 --弹药的权重值之和，用于随机生成弹药类型
    for k, v in pairs(cfg.power) do
        aw = aw + v
    end

    local function rande()
        while(true) do
            if en1 >= cfg.per2[1] and en2 >= cfg.per2[2] then
                return nil
            end
            local e = math.random(1, 2) --随机敌人类型
            if e == 1 and en1 < cfg.per2[1] then
                en1 = en1 + 1
                return e
            elseif e == 2 and en2 < cfg.per2[2] then
                en2 = en2 + 1
                return e
            end
        end
    end

    local function randa()
        if an >= cfg.per3 then
            return nil
        end

        local sum = 0
        local w = math.random(1, aw)
        for k, v in pairs(cfg.power) do
            sum = sum + v
            if sum >= w then
                an = an + 1
                return cfg.flower[k]
            end
        end
    end

    local earea, aarea, efr, afr = {}, {}, {}, {}
    for k = cfg.fr[1], cfg.fr[2] do
        table.insert(earea, k)
        table.insert(aarea, k)
    end
    --随出有敌人的层
    for k = 1, cfg.per1 do
        local i = math.random(1, #earea)
        table.insert(efr, earea[i])
        table.remove(earea, i)
    end
    --随出有弹药的层
    for k = 1, cfg.per3 do
        local i = math.random(1, #aarea)
        table.insert(afr, aarea[i])
        table.remove(aarea, i)
    end

    table.sort(efr, function (a, b)
        return a < b
    end)

    local fe = nil --范围内第一次随机到的敌人

    --随机是否需要跟范围内第一个怪在同一列
    local function isInSameCol()
        math.random(1)
        math.random(1)
        math.random(1)

        local rd = math.random()
        if rd <= cfg.tl then
            return true
        end
        return false
    end

    --随机生成敌人数据
    for k, v in pairs(efr) do
        -- enemyType: 怪物类型  1代表单列怪 2代表双列怪
        local kind, col, hp, enemyType = rande(), 0, 0, 0
        if kind then
            local c = {1, 2, 3, 4, 5} --可以生成敌人的所在列
            if kind == 2 then
                if fe then
                    if isInSameCol() and (fe.k == 2 or (fe.k == 1 and fe.c < #c)) then
                        col = fe.c
                    else
                        table.remove(c, fe.c) --刨除第一个敌人所在的列
                        for k, v in pairs(c) do --双列的敌人，不能随机到最后一列
                            if v == 5 then
                                table.remove(c, k)
                            end
                        end
                        local p = math.random(1, #c)
                        col = c[p]
                    end
                else
                    local p = math.random(1, #c - 1) --双列的敌人，不能随机到最后一列
                    col = c[p]
                end
                hp = math.random(cfg.army2[1], cfg.army2[2])
                enemyType = 2
            else
                if fe and isInSameCol() then
                    col = fe.c
                else
                    if fe and fe.c then
                        table.remove(c, fe.c)
                    end
                    local p = math.random(1, #c)
                    col = c[p]
                end
                hp = math.random(cfg.army1[1], cfg.army1[2])
                enemyType = 1
            end
            local fid = string.format("f%d", v)
            if not self.bFloorInfo[fid] then
                self.bFloorInfo[fid] = {}
            end
            self.bFloorInfo[fid].e = {k = kind, c = col, h = hp, f = areaId, t = 1, enemyType = enemyType}

            if not fe then
                fe = self.bFloorInfo[fid].e
            end
        end
    end

    --随机生成弹药数据
    for k, v in pairs(afr) do
        local fid = string.format("f%d", v)
        if not self.bFloorInfo[fid] then
            self.bFloorInfo[fid] = {}
        end
        local kind, col = randa(), 0
        if kind then
            local c = {1, 2, 3, 4, 5} --可以生成弹药的所在列
            local e = self.bFloorInfo[fid].e
            if e and e.c then --如果该层有弹药的话，需要先把弹药所在的列刨除掉
                --如果敌人占两列，则移除两列
                if e.k == 2 then
                    table.remove(c, e.c)
                    table.remove(c, e.c)
                else
                    table.remove(c, e.c)
                end
            end

            local p = math.random(1, #c)
            col = c[p]
            table.remove(c, p)
            self.bFloorInfo[fid].a = {k = kind, c = col, f = areaId, t = 2}
        end
    end
end

function killTruckVoApi:refreshEnemyPool()
    self.fAreaId = self.fAreaId + 1
    if self.fAreaId >= (self.fMaxAreaId - 1) then
        self.fAreaId = self.fMaxAreaId - 1
    end
    if not self.bFloorInfo then
        self.bFloorInfo = {}
    end
    self.bFloorInfo.area = {self.bFloorCfg[self.fAreaId].fr[1], self.bFloorCfg[self.fAreaId].fr[2]}
    if self.fAreaId == 1 then
        self:refreshFloorInfo(self.fAreaId)
        self:refreshFloorInfo(self.fAreaId + 1)
    else
        self:refreshFloorInfo(self.fAreaId + 1)
    end
end

function killTruckVoApi:setEnemy(enemy, row, col)
    if not self.enemygrids[row] then self.enemygrids[row] = {} end

    self.enemygrids[row][col] = enemy
end

function killTruckVoApi:getEnemy(row, col)
    if self.enemygrids[row] and self.enemygrids[row][col] then
        return self.enemygrids[row][col]
    end
    return nil
end

function killTruckVoApi:getEnemys()
    return self.enemygrids
end

function killTruckVoApi:moveForward(row, col)
    local enemy = self:getEnemy(row, col)
    row = row + 1
    if row > killTruckMath.row then
        row = killTruckMath.row
    else
        self:setEnemy(enemy, row, col)
        self.enemygrids[row - 1][col] = nil
    end
end

function killTruckVoApi:updateCanFire()
    for col = 1, killTruckMath.col do
        self.fireFlagTb[col] = false
        for row = 1, killTruckMath.row do
            if self.enemygrids[row] and (self.enemygrids[row][col] or (col > 1 and self.enemygrids[row][col - 1] and self.enemygrids[row][col - 1].size and self.enemygrids[row][col - 1].size > 1)) then --如果当前列有敌人或者前一列有占用多于1格的敌人时，本列是可以开火攻击的
                self.fireFlagTb[col] = true
                do break end
            end
        end
    end
end

function killTruckVoApi:isCanFire(col)
    if self.fireFlagTb and self.fireFlagTb[col] then
        return true
    end
    return false
end

function killTruckVoApi:reset()
    --清空敌人
    for m = 0, killTruckMath.row do
        for n = 1, killTruckMath.col do
            if self.enemygrids[m] and self.enemygrids[m][n] then
                self.enemygrids[m][n]:destroy()
                self.enemygrids[m][n] = nil
            end
        end
    end
    --清空坦克
    for m = 1, 2 do
        for n = 1, 5 do
            if self.tankgrids[m] and self.tankgrids[m][n] then
                self.tankgrids[m][n]:destroy()
                self.tankgrids[m][n] = nil
            end
        end
    end
    if self.tankgrids[0] and self.tankgrids[0][0] then
        self.tankgrids[0][0]:destroy()
        self.tankgrids[0][0] = nil
    end
    self.tankgrids = {}
    self.enemygrids = {}
    self.tmpTank = nil
    self.kn = 0
    self.fn = 0
    self.rid = 0
    self.en = 0
    self.bFloorInfo = {}
    self.propUseInfo = {}
    self.tankkinds = {}
    self.fAreaId = 0
    self.opLog = {}

    eventDispatcher:dispatchEvent("killtruck.refresh", {action = "kn"})
    eventDispatcher:dispatchEvent("killtruck.refresh", {action = "floor"})
end

function killTruckVoApi:updateKillTruckNum()
    self.kn = self.kn + 1
    eventDispatcher:dispatchEvent("killtruck.refresh", {action = "kn"})
end

function killTruckVoApi:getKillTruckNum()
    return self.kn
end

function killTruckVoApi:updateFloor()
    self.fn = self.fn + 1
    eventDispatcher:dispatchEvent("killtruck.refresh", {action = "floor"})

    if self.fn % acHhjsVoApi:getSyncDataTurnNum() == 0 then
        acHhjsVoApi:requestRandOver()
    end
end

function killTruckVoApi:getFloor()
    return self.fn
end

function killTruckVoApi:updateRound()
    self.rid = self.rid + 1
    if not self.opLog[self.rid] then
        self.opLog[self.rid] = {}
    end
    for k = 1, 2 do
        killTruckVoApi:costPropCoolingCd(k)
    end
end

function killTruckVoApi:getRound()
    return self.rid
end

function killTruckVoApi:addEnemyNum()
    self.en = self.en + 1
    eventDispatcher:dispatchEvent("killtruck.refresh", {action = "en"})
end

function killTruckVoApi:subEnemyNum()
    self.en = self.en - 1
    eventDispatcher:dispatchEvent("killtruck.refresh", {action = "en"})
end

function killTruckVoApi:getEnemyNum()
    return self.en
end

--1：敌方区域生效后，敌人静止两回合，不出生新的敌人或弹药
--2：己方区域生效后，己方坦克所有伤害变为都变为当前坦克的最大伤害，生效一回合
--cd 代表冷却回合，冷却2回合，不算当前回合，所以cd记为3
function killTruckVoApi:setPropTakeEffect(useType)
    if not self.propUseInfo then
        self.propUseInfo = {}
    end
    --take：生效回合数，cd：冷却回合数
    if useType == killTruckMath.propType.ENEMY_TAKEEFFECT then
        self.propUseInfo[useType] = {take = 2, cd = 3}
    elseif useType == killTruckMath.propType.OWNSIDE_TAKEEFFECT then
        self.propUseInfo[useType] = {take = 1, cd = 3}
        --如果是己方生效，则立即生效
        self:setTanksToMaxDmg()
    end
end

--道具是否生效中
function killTruckVoApi:isPropTakeEffect(useType)
    if useType == 0 then
        return false
    end
    if not self.propUseInfo then
        return false
    end
    if self.propUseInfo[useType] and self.propUseInfo[useType].take and self.propUseInfo[useType].take > 0 then
        return true
    end
    return false
end

function killTruckVoApi:costPropTakeEffect(useType)
    if self.propUseInfo[useType] and self.propUseInfo[useType].take then
        self.propUseInfo[useType].take = self.propUseInfo[useType].take - 1
    end
end

--道具是否可以生效（在不在冷却回合中）
function killTruckVoApi:isPropInCoolingCd(useType)
    if useType == 0 then
        return true
    end
    if not self.propUseInfo then
        return true
    end
    if self.propUseInfo[useType] and self.propUseInfo[useType].cd and self.propUseInfo[useType].cd > 0 then
        return true, self.propUseInfo[useType].cd
    end
    return false
end

--道具冷却时间
function killTruckVoApi:costPropCoolingCd(useType)
    if self.propUseInfo[useType] and self.propUseInfo[useType].cd then
        self.propUseInfo[useType].cd = self.propUseInfo[useType].cd - 1
        --道具回合生效时间结束后就清空
        if self.propUseInfo[useType].cd <= 0 then
            self.propUseInfo[useType] = nil
        end
    end
end

--0：可以使用，1：网格中没有坦克或敌人，2：网格中只有一种坦克
function killTruckVoApi:isPropCanUse(useType)
    if useType == 1 then
        -- for m = 1, killTruckMath.row do
        --     for n = 1, killTruckMath.col do
        --         local enemy = self:getEnemy(m, n)
        --         if enemy and enemy.kind then
        --             return 0
        --         end
        --     end
        -- end
        return 0
    elseif useType == 2 then
        local kind = nil
        for m, rgrids in pairs(self.tankgrids) do
            for n, gtank in pairs(rgrids) do
                if m ~= 0 and n ~= 0 then
                    if not kind then
                        kind = gtank.kind
                    elseif kind ~= gtank.kind then
                        return 0
                    end
                end
            end
        end
        if not kind then
            return 1
        end
        return 2
    end
    return 1
end

function killTruckVoApi:updateOpLog(uLog)
    local rid = killTruckVoApi:getRound()
    if not self.opLog[rid] then
        self.opLog[rid] = {}
    end

    --坦克操作日志
    if uLog.beginGrid and uLog.targetGrid then
        table.insert(self.opLog[rid], {op = {uLog.beginGrid.row * 10 + uLog.beginGrid.col, uLog.targetGrid.row * 10 + uLog.targetGrid.col}})
    end

    --敌人出生日志
    if uLog.enemys and next(uLog.enemys) then
        table.insert(self.opLog[rid], {bo = uLog.enemys})
    end

    --敌人移动
    if uLog.isMoving then
        table.insert(self.opLog[rid], {mv = uLog.isMoving})
    end

    --使用道具日志
    if uLog.usp then
        table.insert(self.opLog[rid], {usp = uLog.usp})
    end
end

function killTruckVoApi:getOpLog()
    return self.opLog
end

function killTruckVoApi:getnborn(clear)
    if clear then
        self.bFloorInfo.area = nil
    end
    return self.bFloorInfo
end

function killTruckVoApi:getAreaid()
    return self.fAreaId
end

function killTruckVoApi:main(layerNum)
    local killTruckDialog = G_requireLua("game/scene/gamedialog/killTruckDialog")
    local td = killTruckDialog:create(layerNum)
    local bgLayer = td:initLayer()
    sceneGame:addChild(bgLayer, layerNum)
end
