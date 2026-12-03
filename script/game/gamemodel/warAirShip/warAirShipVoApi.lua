-- 战争飞艇
warAirShipVoApi={
    shipInfoTb=nil,
    ownSkinIdTb=nil, -- {皮肤id:过期时间（0 为永久）}
}

-- 清理数据
function warAirShipVoApi:clear()
    self.shipInfoTb=nil
    self.ownSkinIdTb=nil
end

function warAirShipVoApi:addDragTb(info, sid)
    self:getInfoByShipId(sid).dragTb[info.sid]=info
end

-- 可拖拽的数据
function warAirShipVoApi:getDragTb(sid)
    return self:getInfoByShipId(sid).dragTb
end

function warAirShipVoApi:getShipNum()
    local len=0
    for k,v in pairs(airshipCfg.airshipList) do
        len=len+1
    end
    return len
end

-- 功能是否开启
function warAirShipVoApi:checkSysOpen(showTips)
    local openFlag = true
    local tipStr = ""
    -- 开关没开
    if G_checkSwitchOpen("warAirShip")==false then
        openFlag = false
        tipStr = getlocal("backstage180")
    end
    --玩家等级不足
    local openLv = self:getSysOpenLv() 
    if playerVoApi:getPlayerLevel() < openLv then
        openFlag = false
        tipStr = getlocal("joinNeedLv", {openLv})
    end

    if tipStr ~= "" and showTips == true then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
    end

    return openFlag
end

-- 飞艇功能开启等级
function warAirShipVoApi:getSysOpenLv()
    return tonumber(airshipCfg.openLv)
end


-- 获取当生效的飞艇的内政buff类型和效果值（包括当前设置外观的飞艇内政buff和第一个内政费飞艇科技对应的buff）
-- [[{"id":"b69","v":0.001}],{}]
function warAirShipVoApi:getAllBuffTb()
    local defStrTb={}

    -- 当前外观的飞艇id
    local curAirShipId = warAirShipVoApi:getCurUseShipId()
    local curAirshipCfg = self:getAirShipCfg(curAirShipId)
    if curAirshipCfg then -- 当前外观的飞艇内政buff
        local buffType = curAirshipCfg.buffType
        local buffValue = self:getNzBuffByAirshipId(curAirShipId)
        defStrTb[buffType] = buffValue
    end

    -- for m,n in pairs(airshipCfg.airshipList) do
        -- 策划说只会有一个内政飞艇，此处写死，减少逻辑运算
        local n=self:getAirShipCfg("a1")
        local treeCfg=self:getCfg("tech")[n.tech]
        local techLvTb=self:getInfoByShipId(n.aid).techLvTb
        for k,v in pairs(treeCfg) do
            local techLv=techLvTb[v.tid] or 0
            if techLv>0 then
                if v.techEffectType==1 then
                    local descKey=v.bEffect[1]
                    local value=v.bEffect[2]*techLv
                    if defStrTb[descKey]==nil then
                        defStrTb[descKey]=value
                    else
                        defStrTb[descKey]=defStrTb[descKey]+value
                    end
                end
            end
        end
    -- end

    local buffTb={}
    for m,n in pairs(defStrTb) do
        table.insert(buffTb, {id=m, v=n})
    end
    return buffTb
end


-- 获取飞艇数据
function warAirShipVoApi:getInfoByShipId(sid)
    if self.shipInfoTb and self.shipInfoTb[sid] then
        return self.shipInfoTb[sid]
    else
        return {name="", skinId="", tfLv=1, quality=1, techLvTb={}, dragTb={}, noHas=true}
    end
end

-- 获取飞艇数据
function warAirShipVoApi:getAllShipInfo()
    return self.shipInfoTb
end

-- 获取建筑等级
function warAirShipVoApi:getBuildLv()
    local buildVo=buildingVoApi:getBuildiingVoByBId(116)
    return buildVo and buildVo.level or 0
end

-- 获取背包道具数量
function warAirShipVoApi:getNumByPid(pid)
    local type2=string.sub(pid,1,2)
    local tb=self:getBagTb(type2)
    if tb and tb[pid] then
        if type(tb[pid]) == "number" then
            return tb[pid]
        else
            return tb[pid].level
        end
    end
    return 0
end

-- 配置读取
function warAirShipVoApi:getCfg(key)
    local cfg = nil
    if key ~= nil then
        cfg = airshipCfg[key]
    else
        cfg = airshipCfg
    end
    return cfg
end

-- 通过飞艇id和buff的key获取对应的加成值
function warAirShipVoApi:getTroopsAddById(airShipId, buffkey)
    local addValue = 0
    -- 飞艇科技
    local techAddValue = self:getTechAddBuff(airShipId, buffkey)
    -- 飞艇皮肤对飞艇科技的加成 (向下取整)
    local addRate = 0
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    if spAttUpAll and spAttUpAll.add and spAttUpAll.add > 0 then
        addRate = spAttUpAll.add
    end
    addValue = addValue + math.floor(techAddValue*(1+addRate))

    return addValue
end

--获取指定飞艇科技对应的buff加成 airShipId -- 飞艇ID  isNZ -- 是不是内政效果
function warAirShipVoApi:getTechAddBuff(airShipId, buffkey, isNZ)
    if airShipId == nil then
        do return 0 end
    end
    local addValue = 0
    local asCfg=self:getAirShipCfg(airShipId) -- 飞艇配置
    if asCfg then
        local techTreeCfg=self:getCfg("tech")[asCfg.tech] -- 科技树配置
        local techLvTb = self:getInfoByShipId(airShipId).techLvTb-- 对应飞艇的科技信息
        for k,v in pairs(techLvTb) do        
            local singleTechCfg = techTreeCfg[k]
            local attTb = singleTechCfg.attr
            if isNZ == true then
                attTb = singleTechCfg.bEffect
            end
            if buffkey == "add" then -- 带兵量增加
                if attTb and attTb[1] and attTb[2] and attTb[1] == buffkey then
                    addValue = addValue + (v * attTb[2])
                end
            else -- 其余的buff
    
            end
        end
    end

    return addValue
end

-- 获取天赋技能等级上限
function warAirShipVoApi:getTalentLvLimit(talentSkillId, aid)
    local skillCfg=airshipCfg.talent[talentSkillId]
    local lvMax = skillCfg.maxLv
    local add1 = warAirShipStrengApi:getTFMaxLv_addNum(aid)
    local add2 = self:getBuffValueByKey("talentSkill")

    return lvMax + add1 + add2
end

function warAirShipVoApi:getWeaponLvLimit(skillId)
    local weaponCfg = airshipCfg.skill[skillId]
    local cfgLvMax = weaponCfg.maxLv
    local add_skin = self:getBuffValueByKey("skill")

    return cfgLvMax + add_skin
end

-- 获取道具配置
function warAirShipVoApi:getCfgByPid(pid)
    local typeTwo=string.sub(pid,1,2)
    local type=string.sub(typeTwo,1,1)
    local cfg=nil
    if type=="p" then
        cfg=airshipCfg.propList[pid] --道具
    elseif type=="s" then
        if typeTwo=="sf" then
            cfg=airshipCfg.sfragmentList[pid] --武器碎片
        else
            cfg=airshipCfg.skill[pid] --武器
        end
    elseif type=="f" then
        cfg=airshipCfg.fragmentList[pid] --飞艇碎片
    end
    return cfg
end

-- 获取背包数据
function warAirShipVoApi:getBagTb(typeTwo)
    if typeTwo==nil then
        return self.bagTb
    end

    local type=string.sub(typeTwo,1,1)
    local tb={}
    if self.bagTb then
        if type=="p" then
            tb=self.bagTb.props --道具
        elseif type=="s" then
            if typeTwo=="sf" then
                tb=self.bagTb.wf --武器碎片
            else
                tb=self.bagTb.weapons --武器
            end
        elseif type=="f" then
            tb=self.bagTb.af --飞艇碎片
        end
    end
    return tb
end

-- 当前飞艇能否升级
function warAirShipVoApi:getCurUseShipCanLv()
    return false
end


-- 抽奖信息

-- "l11": 5,//今日资源抽奖次数
-- "t": 1742140800,//零点时间戳
-- "l2": 0,//是否首次钻石抽奖
-- "n": 5,//今日累计抽奖次数(资源+钻石)
-- "l12": 0,//今日钻石抽奖次数
-- "ln": 0,//今日钻石抽奖到第几次（用来计算额外奖励）
-- "l1": 1//是否首次资源抽奖
-- "b": 0//可领取额外奖励宝箱数量
function warAirShipVoApi:getLottery()
    return self.lottery
end

-- 获取某个飞艇的配置
function warAirShipVoApi:getAirShipCfg(aid)
    return airshipCfg.airshipList[aid]
end

function warAirShipVoApi:initData(data)
    -- 飞艇信息
    if data.info then
        self.shipInfoTb={}
        for k,v in pairs(data.info) do
            local obj={}
            obj.sid=k
            obj.name=v[1] --名字
            obj.skinId=v[2] --皮肤id
            obj.quality=v[3] --品质
            obj.techLvTb=v[4] --科技
            obj.dragTb={} --核心
            for m,n in pairs(v[5]) do
                obj.dragTb[m]=airshipCfg.skill[m]
                obj.dragTb[m].x=n[1]
                obj.dragTb[m].y=n[2]
            end
            obj.tfLv=v[6]

            self.shipInfoTb[k]=obj
            self:resetDragMap(k)

            obj.dragTb2=G_clone(obj.dragTb) --核心(备份的数据，用于还原)
        end
    end

    if self.bagTb==nil then
        self.bagTb={}
    end

    if data.props then
        self.bagTb.props={}
        for k,v in pairs(data.props) do
            if v>0 then
                self.bagTb.props[k]=v
            end
        end
    end

    if data.wf then
        self.bagTb.wf={} --武器碎片
        for k,v in pairs(data.wf) do
            if v>0 then
                self.bagTb.wf[k]=v
            end
        end
    end

    if data.lottery then
        self.lottery=data.lottery --抽奖信息
        local lotteryData = data.lottery
        if G_isToday(lotteryData.t) or lotteryData.t == 0 then
            self.lottery = lotteryData
        else
            self.lottery = {
                l11=0,
				n=0,
				l12=0,
				b=0,
				l1=0,
				l2=0,
				ln=self.lottery.ln or 0,
				t=lotteryData.t
            }
        end
    end

    if data.af then
        self.bagTb.af={} --飞艇碎片
        for k,v in pairs(data.af) do
            if v>0 then
                self.bagTb.af[k]=v
            end
        end
    end

    if data.showid then
        self.curUseShipId=data.showid --基地展示的飞艇id
        if buildings.allBuildings[116] then
            buildings.allBuildings[116]:showBuildAnim()
        end
    end

    if data.weapons then
        self.bagTb.weapons={} --武器

        for k,v in pairs(data.weapons) do
            self.bagTb.weapons[k]=airshipCfg.skill[k]
            self.bagTb.weapons[k].level=v
        end
    end

    if data.skins then
        self.ownSkinIdTb=data.skins --皮肤
    end

    if data.stats then
        self.stats=data.stats --派出的飞艇
        if data.stats.m and data.stats.m[1] then -- 军演上阵的飞艇
            warAirShipTroopsVoApi:setAirShipId(5, data.stats.m[1])
        end

        self:updateAlienWeaponAirshipList(data.stats)
    end

    self:resetBuff()
end

function warAirShipVoApi:getStats()
    return self.stats or {}
end

-- 异星武器执行护航任务的飞艇信息
function warAirShipVoApi:updateAlienWeaponAirshipList(statusTb)
    if statusTb and statusTb.a then
        for i = 1, 3, 1 do -- 重置异星武器飞艇的出征信息
            warAirShipTroopsVoApi:setAirShipId(34+i, nil)
        end

        for k,v in pairs(statusTb.a) do
            -- 同步异星武器护航任务的派出去的飞艇信息
            if k=="aweapon1" then
                warAirShipTroopsVoApi:setAirShipId(35,v)
            elseif k=="aweapon2" then
                warAirShipTroopsVoApi:setAirShipId(36,v)
            elseif k=="aweapon3" then
                warAirShipTroopsVoApi:setAirShipId(37,v)
            end
        end

        if self.stats == nil then
            self.stats = {}
        end
        self.stats.a = statusTb.a
    end

    -- 战机革新死斗防守
    if statusTb and statusTb.z and statusTb.z then
        planeZjgxVoApi:setDefenseTroopsInfo({airShipId=statusTb.z[1]})
    end
end

-- 重置飞艇生效的buff
function warAirShipVoApi:resetBuff()
    -- 当前装备的飞艇原始buff
    local curAID = self:getCurUseShipId()
    local curCfg=airshipCfg.airshipList[curAID]

    local buffTb={}
    local buildLv=self:getBuildLv()
    if buildLv>0 then
        local buildCfg=buildingCfg[20]
        local buildType=tonumber(Split(buildCfg.buffEffectType,",")[buildLv])
        local buildValue=tonumber(Split(buildCfg.buffEffectValue,",")[buildLv])
        if buildType~=1 then
            buildType=tonumber(Split(buildCfg.buffEffectType,",")[buildLv-1])
            buildValue=tonumber(Split(buildCfg.buffEffectValue,",")[buildLv-1])
        end
        -- local value=1*(1+buildValue)
        local curBuff={}
        curBuff[curCfg.buffType]=buildValue
        table.insert(buffTb, curBuff)
    end

    -- 所有的内政飞艇科技树（策划说只有一个内政飞艇）
    -- local nzCfg=airshipCfg.airshipList["a1"]
    -- local techTreeCfg=airshipCfg.tech[nzCfg.tech]
    -- local techLvTb=self:getInfoByShipId("a1").techLvTb
    -- for k,v in pairs(techLvTb) do
    --     local buff=techTreeCfg[k].bEffect
    --     buff[2]=buff[2]*v
    --     local buff2={}
    --     buff2[buff[1]]=buff[2]
    --     table.insert(buffTb, buff2)
    -- end
    return buffTb
end

function warAirShipVoApi:getWeaponsTb()
    return self.bagTb.weapons
end

function warAirShipVoApi:getWeaponsTb_sort(shipId)
    local zpTb={}
    for k,v in pairs(self.shipInfoTb) do
        for m,n in pairs(v.dragTb) do
            zpTb[n.sid]=k --zpTb[技能id]=飞艇id
        end
    end

    local owerN=-9000000 --当前飞艇装配的
    local zpN=-8000000 --其他飞艇装配的
    local lvN=-1000 --等级排序

    local tb={}
    local weaponsTb=G_clone(self.bagTb.weapons)
    for k,v in pairs(weaponsTb) do
        v.index=v.index+v.level*lvN
        if zpTb[v.sid] then
            v.index=zpN+v.index
            if zpTb[v.sid]==shipId then
                v.index=owerN+v.index
            end
        end
        table.insert(tb, v)
    end

    local function sortFun(a,b)
        if a.index<b.index then
            return true
        end
    end
    table.sort(tb, sortFun)

    return tb
end

function warAirShipVoApi:getWeaponsLvById(sid)
    if self.bagTb.weapons[sid] then
        return self.bagTb.weapons[sid].level
    else
        return 1
    end
end

-- 单纯的刷数据
function warAirShipVoApi:reqData(reqSelf, callFun, updateData)
    local function initDataFun(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            self:initData(sData.data.userairship)
            if (callFun and G_checkCanRrefreshAfterRequest(reqSelf)) or (updateData == true) then
                callFun()
            end
        end
    end
    socketHelper:airship_refresh(initDataFun)
end

--  重置拖拽的地图数据
function warAirShipVoApi:resetDragMap(sid)
    if airshipCfg.airshipList[sid].airShipType==1 then
        do return end
    end
    local bkgX,bkgY,bkgW,bkgH,cellW=self:getDragCellData(sid)
    local dragTb=self:getDragTb(sid)
    for k,v in pairs(dragTb) do
        local sx=bkgX+v.x*cellW
        local sy=bkgY-bkgH+v.y*cellW
        local sw=v.space[1]*cellW
        local sh=v.space[2]*cellW
        v.rect=CCRect(sx, sy, sw, sh)
    end

    local openIdTb=warAirShipHXVoApi:getAllOpenCellIdTb(sid)
    self.dragMapTb={}
    for i=1,bkgH/cellW do
        self.dragMapTb[i]={}
        for j=1,bkgW/cellW do
            self.dragMapTb[i][j]=1
            local cellId=(i-1)*(bkgW/cellW)+j
            if openIdTb["o"..cellId]=="open" then
                self.dragMapTb[i][j]=0
            end
            for k,v in pairs(dragTb) do
                if i>v.y and i<=v.y+v.space[2] and j>v.x and j<=v.x+v.space[1] then
                    self.dragMapTb[i][j]=v.sid
                end
            end
        end
    end
    
    -- print("jsdlfjdsljf")
    -- G_dayin(self.dragMapTb)
end

--  把核心添加到地图上
function warAirShipVoApi:addMap(tid, sid)
    local shipCfg=airshipCfg.airshipList[sid]
    local dragTb=self.shipInfoTb[sid].dragTb
    local maxNum=shipCfg.sNumLimit
    local hasNum=0
    for k,v in pairs(dragTb) do
        hasNum=hasNum+1
    end
    if hasNum>=maxNum then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_streng_hc_max"),28)
        return false
    end

    local info=nil
    for k,v in pairs(airshipCfg.skill) do
        if k==tid then
            info=v
        end
    end
    print("jfsdlfjdls....", tid, sid)

    -- find x,y
    local posTb=shipCfg.maxSpace
    local dragTb=self:getDragTb(sid)
    for i=1,posTb[2] do
        for j=1,posTb[1] do
            if self.dragMapTb[i][j]==0 then
                local isOk=true
                for m=0,info.space[2]-1 do
                    for n=0,info.space[1]-1 do
                        print("a.....a", "i", i, "j", j, "m", m, "n", n, "i+m", i+m, "j+n", j+n)
                        G_dayin(self.dragMapTb)
                        if self.dragMapTb[i+m]==nil or self.dragMapTb[i+m][j+n]==nil or self.dragMapTb[i+m][j+n]~=0 then
                            isOk=false
                        end
                    end
                end
                if isOk==true then
                    info.x=j-1
                    info.y=i-1
                    self:addDragTb(info, sid)
                    self:resetDragMap(sid)
                    return true
                end
            end
        end
    end

    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_streng_hx_noSpace"),28)
    return false
end

-- 根据点击坐标查找可拖动范围内的物体
function warAirShipVoApi:getDragInfo(x,y,sid)
    local dragTb=self:getDragTb(sid)
    for k,v in pairs(dragTb) do
        local vp=v.rect.origin
        local vs=v.rect.size
        if x>=vp.x and y>=vp.y and x<=vp.x+vs.width and y<=vp.y+vs.height then
            return k,v
        end
    end
end

-- 检测是否有相交，能否放下
function warAirShipVoApi:canDown(bkgRect, spRect, dragId, sid)
    if Math_checkContainsRect(bkgRect, spRect)==true then
        local dragTb=self:getDragTb(sid)
        for k,v in pairs(dragTb) do
            if k~=dragId and Math_checkIntersectsRect(spRect,v.rect)==true then
                return false
            end
        end

        local bkgX,bkgY,bkgW,bkgH,cellW=self:getDragCellData(sid)
        local openIdTb=warAirShipHXVoApi:getAllOpenCellIdTb(sid)
        local posTb=airshipCfg.airshipList[sid].maxSpace
        G_dayin(self.dragMapTb)
        for i=1,posTb[2] do
            for j=1,posTb[1] do
                if self.dragMapTb[i][j]~=0 and self.dragMapTb[i][j]~=dragId then
                    local sx=bkgX+(j-1)*cellW
                    local sy=bkgY-bkgH+(i-1)*cellW
                    local rect=CCRect(sx, sy, cellW, cellW)
                    print("aaaa....", i, j, Math_checkIntersectsRect(spRect, rect))
                    local x1=spRect.origin.x
                    local y1=spRect.origin.y
                    local x11=x1+spRect.size.width
                    local y11=y1+spRect.size.height

                    local x2=rect.origin.x
                    local y2=rect.origin.y
                    local x22=x2+rect.size.width
                    local y22=y2+rect.size.height

                    print("x1...", x1, y1, x11, y11,   x2, y2, x22, y22)
                    if Math_checkIntersectsRect(spRect, rect)==true then
                        return false
                    end
                end
            end
        end
        return true
    end
    return false
end

-- 可拖拽的数据
function warAirShipVoApi:moveDragSp(id, x, y, sid)
    local dragTb=self:getDragTb(sid)
    dragTb[id].rect.origin.x=dragTb[id].rect.origin.x+x
    dragTb[id].rect.origin.y=dragTb[id].rect.origin.y+y

    local bkgX,bkgY,bkgW,bkgH,cellW,hNum,lNum=self:getDragCellData(sid)
    dragTb[id].x=math.ceil((dragTb[id].rect.origin.x-bkgX)/cellW)
    dragTb[id].y=math.ceil((dragTb[id].rect.origin.y-(bkgY-bkgH))/cellW)
    return dragTb[id].rect
end

-- 还原可拖拽的数据
function warAirShipVoApi:resetDragTb(sid)
    self:getInfoByShipId(sid).dragTb=G_clone(self:getInfoByShipId(sid).dragTb2)
end

-- 可拖拽的容器信息
function warAirShipVoApi:getDragCellData(sid)
    local posTb=airshipCfg.airshipList[sid].maxSpace
    local cellW=self:getDragCellW()
    local hNum=posTb[2]
    local lNum=posTb[1]
    local bkgW=lNum*cellW
    local bkgH=hNum*cellW
    local bkgX=(G_SW-bkgW)*0.5-35
    local bkgY=G_SH-260
    return bkgX,bkgY,bkgW,bkgH,cellW,hNum,lNum
end

-- 可拖拽的单元格宽度
function warAirShipVoApi:getDragCellW()
    return 74
end

-- 飞艇建筑携带的buff的配置
function warAirShipVoApi:getBuildBuff(buffType, lv) -- 1 内政效果 2 抽奖资源消耗减少的效果
    local buildLv
    if lv == nil then
        buildLv = self:getBuildLv()
    else
        buildLv = lv
    end
    local buildCfg=buildingCfg[20]
    local buffValue = 0
    if buildLv > 0 then
        local buildType=tonumber(Split(buildCfg.buffEffectType,",")[buildLv])
        if buildType~=buffType and (buildLv-1) > 0 then
            buffValue=tonumber(Split(buildCfg.buffEffectValue,",")[buildLv-1])
        elseif buildType == buffType then
            buffValue=tonumber(Split(buildCfg.buffEffectValue,",")[buildLv])
        end
    end
    return buffValue
end

-- 获取某个飞艇携带的内政buff值
function warAirShipVoApi:getNzBuffByAirshipId(aid)
    local buffValue = 0
    local buildBuffValue = self:getBuildBuff(1) -- 建筑的buff加成值
	local buildBuffValue=1*(1+buildBuffValue)
    local asCfg = self:getAirShipCfg(aid)

	local cfgValue = asCfg.value -- buff基础值
	local buffValue = buildBuffValue * cfgValue
    return buffValue
end

function warAirShipVoApi:getCostTb()
    local goldNum=airshipCfg.gemMul
    local goldCost1=airshipCfg.drawGems
    local goldCost10=airshipCfg.mulDrawGems


    local resDrawNum = self.lottery.l11 -- 当前资源抽奖的次数
    local resNum=airshipCfg.resMul
    local resCostIdx=resDrawNum+1--当前稀土购买次数
    local rIdx=math.min(#airshipCfg.drawRes, resCostIdx) 

    local resCostBuff = self:getBuildBuff(2) -- 飞艇建筑本身携带的抽奖消耗资源减少的buff

    local resCost1=airshipCfg.drawRes[rIdx]
    local resCost10=0

    for i=resCostIdx,resDrawNum+resNum do
        local rx=math.min(#airshipCfg.drawRes, i) 
        resCost10=resCost10+airshipCfg.drawRes[rx]
    end

    local hasNum=self:getNumByPid("p1") or 0
    local costP1=0
    local costP10=0
    if hasNum>=1 then
        goldCost1=0
        costP1=1
    end
    if hasNum>=10 then
        goldCost10=0
        costP10=10
    end

    local isFree=self:checkHasFreeGemLottory()
    if isFree==true then
        goldCost1=0
        costP1=0
    end

    if resCostBuff > 0 then
        resCost1 = math.ceil(resCost1 * (1 - resCostBuff))
        resCost10 = math.ceil(resCost10 * (1 - resCostBuff))
    end
    -- print("sljflfdsjf", hasNum, costP1, self.lottery.l2, goldCost1)
    -- print("..z...", resCost1,resCost10,resNum,goldCost1,goldCost10,goldNum,costP1,costP10)

    return resCost1,resCost10,resNum,goldCost1,goldCost10,goldNum,costP1,costP10
end

-- 判断是不是有免费的钻石抽奖次数
function warAirShipVoApi:checkHasFreeGemLottory()
    local hasFree = false
    local lottoryInfo = warAirShipVoApi:getLottery()
    if lottoryInfo and G_isToday(lottoryInfo.t) == true then -- 当天
        hasFree = lottoryInfo.l12 <= 0
    else
        hasFree = true
    end
    return hasFree
end

function warAirShipVoApi:getSaleReward(item, saleNum)
    local bRet = {}
    if item then
        local cfg = self:getCfgByPid(item.key)
        if cfg.resolveGet then
            bRet = FormatItem(cfg.resolveGet)
        end
    end
    for k, v in pairs(bRet) do
        v.num = v.num * saleNum
    end
    return bRet
end

-- 获取当前使用飞艇
function warAirShipVoApi:getCurUseShipId()
    return self.curUseShipId or "a1"
end

-- 飞艇名字
function warAirShipVoApi:getAirShipName(aid)
    return getlocal("warAirShip_airShip_name_"..aid)
end

-- 获取技能描述
function warAirShipVoApi:getSkillDesc(sid, skillLv)
    local bType = string.sub(sid,1,2)
    if bType=="sf" then
        local skillName = getlocal("airship_skill_name_s"..string.sub(sid,3))
        local nameStr=getlocal("warAirShip_sp_name_sp", {skillName})
        local descStr=getlocal("airship_skill_sp_desc", {skillName}) 
        return nameStr, descStr
    end
    local slv=skillLv or warAirShipVoApi:getWeaponsLvById(sid)
    local nameStr=getlocal("airship_skill_name_"..sid)
    local skillCfg=airshipCfg.skill[sid]
    local descStr="airship_skill_desc_"..sid.."_"..skillCfg.descType[slv]
    local parmTb={}
    local valueTb=skillCfg.value[slv]
    local valueTypeTb=skillCfg.valueType[slv]
    local attValueTb = {}
    for k,v in pairs(valueTb) do
        -- 1=百分比型，2=数值型，3=属性文本，4=战舰文本，5=技能文本
        local str=""
        local type=valueTypeTb[k]
        local valueStr = "--"
        if type==1 then
            str=(v*100)
        elseif type==2 then
            str=v
        elseif type==3 then
            str=getlocal("property_"..v)
        elseif type==4 then
            if v == 0 then
                str=getlocal("shipType_all")
            else
                str=getlocal("ship_name"..v)
            end
        elseif type==5 then
            str=getlocal("airship_skill_name_"..v)
        end
        table.insert(parmTb, str)

        if type == 1 then
            valueStr = str.."%"
        else
            valueStr = str
        end
        if warAirShipStrengApi:checkHxTitleCanAdd(sid, k) == true then
            table.insert(attValueTb, valueStr)
        end
    end
    descStr=getlocal(descStr, parmTb)

    return nameStr,descStr, attValueTb
end

-- 显示主界面
function warAirShipVoApi:showMainDialog(layerNum)
    -- 等级不足
    local openLv = self:getCfg("openLv")
    if tonumber(playerVoApi:getPlayerLevel()) < tonumber(openLv) then
        local tipStr = getlocal("exchangeGrade", {openLv})
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28)
        do return end
    end

    require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipDialog"
    local td=warAirShipDialog:new()
    local tbArr={}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("airship_build_name"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 显示仓库界面
function warAirShipVoApi:showStoreDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipStoreDialog"
    local td=warAirShipStoreDialog:new()
    local tbArr={getlocal("warAirShip_store_tab1"), getlocal("warAirShip_store_tab2")}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("warAirShip_btn_ck"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 显示获取界面
function warAirShipVoApi:showGetDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipGetDialog"
    local td=warAirShipGetDialog:new()
    local tbArr={}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("warAirShip_btn_hq"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 显示技能树技能界面
function warAirShipVoApi:showSkillTrePanel(parent, layerNum, info, tid, callFun)
    print("显示技能树技能界面 ")
    require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipTechInfoPanel"
    local td=warAirShipTechInfoPanel:new(parent)
    td:init(layerNum+1, info, tid, callFun)
end

-- 显示核心升级界面 
function warAirShipVoApi:showHXLvInfo(layerNum, tid, sid, callFun, btnType)
    print("显示核心升级界面 ")
    require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipHXLvPanel"
    local td=warAirShipHXLvPanel:new()
    td:init(layerNum+1, tid, sid, callFun, btnType)
end

-- 战争飞艇天赋升级界面
function warAirShipVoApi:showTFLvPanel(layerNum, info, showLv, upgradeCallBack)
    print("战争飞艇天赋升级界面")
    require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipTFLvPanel"
    local td=warAirShipTFLvPanel:new()
    td:init(layerNum+1, info, showLv, upgradeCallBack)
end

-- 分解
function warAirShipVoApi:showFJDialog(layerNum, item, cfg, callBack)
  require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipFJPanel"
  local sd=warAirShipFJPanel:new()
  sd:init(layerNum+1, item, cfg, callBack)
end

-- 合成
function warAirShipVoApi:showHCDialog(layerNum, item, cfg, callBack)
  require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipHCPanel"
  local sd=warAirShipHCPanel:new()
  sd:init(layerNum+1, item, cfg, callBack)
end

-- 抽奖
function warAirShipVoApi:showUseDialog(layerNum, item, callBack, drawNum,ptb)
  require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipUsePanel"
  local sd=warAirShipUsePanel:new()
  sd:init(layerNum+1, item, callBack, drawNum,ptb)
end

-- 显示强化界面
function warAirShipVoApi:showStrengDialog(callFun,layerNum,gotTabIdx,curPage)
    -- 建筑没升级
    local buildLv=warAirShipVoApi:getBuildLv()
    if buildLv and buildLv <= 0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30418"),30)
        do return end
    end

    require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipStrengDialog"
    require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipStrengTab1"
    require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipStrengTab2"
    require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipStrengTab3"

    local td=warAirShipStrengDialog:new(callFun,layerNum, gotTabIdx,curPage)
    local tbArr={getlocal("warAirShip_strengBtn_gz"), getlocal("warAirShip_strengBtn_kj"), getlocal("warAirShip_strengBtn_zz")}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("warAirShip_btn_qh"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 天赋技能等级详情弹板 isHx -- 是不是需要手动装配的技能
function warAirShipVoApi:showTalentLvInfoSD(layerNum, talentSkillId, talentLv, isHx)
    require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipTalentLvInfoSD"
    local td=warAirShipTalentLvInfoSD:new()
    td:init(layerNum+1, talentSkillId, talentLv, isHx)
end

-- 合成成功界面
function warAirShipVoApi:showHCSuccessDialog(aid, callBack)
    G_ap("public/warAirShip/warAirShip_hc", 1, true)

    local picSp=G_showAirShip(aid, nil, true)
    local nameStr=getlocal("warAirShip_airShip_name_"..aid)
    -- 飞艇天赋技能描述
    local shipCfg = warAirShipVoApi:getAirShipCfg(aid)
    local talentSkillId = shipCfg.bindSid
    local skillDesc
    if talentSkillId ~= nil then
        skillDesc = warAirShipStrengApi:getTFDesc(talentSkillId, 1)
    else
        skillDesc = getlocal("warAirShip_hc_successDesc")
    end
    local titleStr=getlocal("warAirShip_hc_get_title")
    -- 飞艇技能图标
    local skillIconPic=warAirShipStrengApi:getHxIconPic(talentSkillId)

    local layerNum=3
    local touchNum=100
    local function removeFun()
        if self.maskSp then
            self.maskSp:stopAllActions()
            self.maskSp:removeFromParentAndCleanup(true)
            self.maskSp = nil
        end
    end
    self.maskSp=G_addScale9Sp(sceneGame, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=100, layerNum=layerNum, callFun=removeFun, touchNum=touchNum} )
    local bkgSp=G_addSp(self.maskSp, G_getC(self.maskSp), "warAirShip_hcEffBkg.png", {anchorCcp=ccp(0.5,0.5), opacity=0, scale=0, childNum=1,layerNum=layerNum, touchNum=touchNum+1})
    local titleLb=G_addLb(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)-10), titleStr, G_getLS(25,18), {anchorCcp=ccp(0.5,0), boldFlag=true, fColor=G_PropertyColor23})

    local contentBkg=G_addScale9Sp(bkgSp, ccp(320,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(300,230), {anchorCcp=ccp(0,0), opacity=0} )
    local descLbW = G_getW(contentBkg)-20
    -- 名字
    local nameBkg=G_addSp(contentBkg, ccp(0,G_getH(contentBkg)), "warAirShip_hcNameBkg.png", {anchorCcp=ccp(0,1)})
    local nameLb=G_addLb(nameBkg, ccp(16, G_getH(nameBkg)*0.5), nameStr, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    -- 图标
    local iconBkg
    local skillIcon
    if talentSkillId ~= nil then
        local iconScale = 0.5
        local quality=self:getCfg("talent")[talentSkillId].quality
        iconBkg=G_addSp(contentBkg, ccp(G_getW(contentBkg) - 30, nameBkg:getPositionY() - G_getH(nameBkg) - 20), G_iconBkg_new_tb[quality], {anchorCcp=ccp(1, 1), scale=iconScale})
        skillIcon=G_addSp(iconBkg, getCenterPoint(iconBkg), skillIconPic, {anchorCcp=ccp(0.5, 0.5)})
    else
        
    end
    
    -- 描述
    local descLb = G_addLabelView(contentBkg, layerNum, ccp(10, 10), CCSizeMake(descLbW, 110), skillDesc, {fontsize=G_getLS(20,16), anchorCcp=ccp(0, 0), touchNum=touchNum+2})
    if talentSkillId == nil then
        descLb:setPositionY(65)
    end
    nameBkg:setVisible(false)
    nameLb:setVisible(false)
    descLb:setVisible(false)
    if talentSkillId ~= nil then
        iconBkg:setVisible(false)
        skillIcon:setVisible(false)
    end

    local function callFun()
        nameBkg:setVisible(true)
        nameLb:setVisible(true)
        descLb:setVisible(true)
        if talentSkillId ~= nil then
            iconBkg:setVisible(true)
            skillIcon:setVisible(true)
        end
    end
    E_dealyFun(self.maskSp, 0.5, callFun)
    
    G_addOneEff(self.maskSp, ccp(203,566), 15, "warAirShip_hcEff", {delay = 0.05, scale = 2, childNum=200, isOne=true})

    E_fadeIn(bkgSp, 6/30)
    E_scaleTo(bkgSp, 1.2, 6/30)
    E_scaleTo(bkgSp, 1, 5/30, nil, 6/30)

    local addH = 66
    local shipSp=picSp
    shipSp:setPosition(ccp(203,566+addH))
    shipSp:setScale(0.6)
    shipSp:setOpacity(0)
    local childSp=tolua.cast(shipSp:getChildByTag(11),"CCSprite")
    if childSp then
        childSp:setOpacity(0)
    end
    self.maskSp:addChild(shipSp, 100)
    self.shipSp=shipSp
    
    local function callFun()
        if self.shipSp then
            self.shipSp:stopAllActions()
            self.shipSp:removeFromParentAndCleanup(true)
            self.shipSp = nil
        end
        local shipSp2=G_showAirShip(aid)
        shipSp2:setPosition(ccp(163,546+addH))
        shipSp2:setScale(0.6)
        self.maskSp:addChild(shipSp2, 100)

        local up=CCMoveBy:create(1,CCPointMake(0,4))
        local down=CCMoveBy:create(1,CCPointMake(0,-4))
        local acArr=CCArray:create()
        acArr:addObject(up)
        acArr:addObject(down)
        local seq=CCSequence:create(acArr)
        shipSp2:runAction(CCRepeatForever:create(seq))
    end
    E_fadeIn(shipSp, 6/30, callFun, 6/30)
    local moveTo=CCMoveTo:create(12/30, ccp(163,546+addH))
    local EaseExponential = CCEaseExponentialIn:create(moveTo)
    local acArr=CCArray:create()
    acArr:addObject(EaseExponential)
    local seq=CCSequence:create(acArr)
    shipSp:runAction(seq)
end

----------------------------- 飞艇皮肤 -----------------------------
-- 开关
function warAirShipVoApi:skinIsOpen(showTips)
    -- do return true end
    local isOpen = G_checkSwitchOpen("asSkinSwitch")
    if showTips == true and isOpen == false then
        G_showTipsDialog(getlocal("backstage180"))
    end
    return isOpen
end

function warAirShipVoApi:getSkinCfg(skinIdx)
    if skinIdx then
        return airshipCfg.skin[tonumber(skinIdx)]
    end
    return airshipCfg.skin
end

-- 皮肤图标、名字、强度
function warAirShipVoApi:getSkinIconAndName(skinId)
    local strengthValue = airshipCfg.skin[skinId].strength
    return "airshipSkin_"..skinId..".png", getlocal("asSkin_name"..skinId), strengthValue
end

-- 皮肤强度
function warAirShipVoApi:getSkinStrength(skinIdx)
    local strength = 0

    return strength
end

-- 当前拥有的飞艇皮肤
function warAirShipVoApi:getOwnSkin()
    return self.ownSkinIdTb or {}
end

-- 皮肤的使用属性
function warAirShipVoApi:getUseAtt(skinId)
    if skinId then
        local skinCfg = self:getSkinCfg(skinId)
        if skinCfg then
            return skinCfg.attUp1
        end
    end
    return nil
end

-- 皮肤的拥有属性
function warAirShipVoApi:getOwnAtt(skinId)
    local cd = self:getSkinDataById(skinId)
    if skinId and (cd == nil or cd == 0 or (cd > 0 and base.serverTime > cd)) then
        local skinCfg = self:getSkinCfg(skinId)
        if skinCfg then
            return skinCfg.attUp2, skinCfg.spAttUp2
        end
    end
    return nil
end

-- 一个皮肤的拥有属性、使用属性
function warAirShipVoApi:getSkinAttById(skinId)
    local attUpForAll = {}
    local spAttUpAll = {}

    local ownAtt = {} -- 拥有属性
    local useAtt = {} -- 使用属性
    
    local skinCfg = self:getSkinCfg(skinId)
    if skinCfg then
        if skinCfg.attUp2 then
            for k2,v2 in pairs(skinCfg.attUp2) do
                if attUpForAll[k2] == nil then
                    attUpForAll[k2] = v2
                else
                    attUpForAll[k2] = attUpForAll[k2] + v2
                end
            end
        end

        if skinCfg.spAttUp2 then
            for k2,v2 in pairs(skinCfg.spAttUp2) do
                if spAttUpAll[k2] == nil then
                    spAttUpAll[k2] = v2
                else
                    spAttUpAll[k2] = spAttUpAll[k2] + v2
                end
            end
        end
        -- 拥有属性
        for k, v in pairs(attUpForAll) do
            local strTb = G_getBuffDesc(k,v)
            if strTb and SizeOfTable(strTb) > 0 then
                table.insert(ownAtt,{strTb[1].."+"..strTb[2]})
            end
        end

        for k, v in pairs(spAttUpAll) do
            local strTb = G_getBuffDesc(k,v)
            if strTb and SizeOfTable(strTb) > 0 then
                table.insert(ownAtt,{strTb[1].."+"..strTb[2]})
            end
        end
        -- 使用属性
        local temp = {}
        if skinCfg.attUp1 then
            for k2,v2 in pairs(skinCfg.attUp1) do
                if temp[k2] == nil then
                    temp[k2] = v2
                else
                    temp[k2] = temp[k2] + v2
                end

            end
        end
        for k, v in pairs(temp) do
            local strTb = G_getBuffDesc(k,v)
            if strTb and SizeOfTable(strTb) > 0 then
                table.insert(useAtt,{strTb[1].."+"..strTb[2]})
            end
        end
    end
    return ownAtt, useAtt
end

-- 当前所有皮肤生效的属性汇总
function warAirShipVoApi:getTotalAtt()
    local attUpForAll = {}
    local spAttUpAll = {}
    local skinList = self:getOwnSkin()
    for k,v in pairs(skinList) do
        if v and v == 0 then
            local skinCfg = self:getSkinCfg(k)
            if skinCfg then
                if skinCfg.attUp2 then
                    for k2,v2 in pairs(skinCfg.attUp2) do
                        if attUpForAll[k2] == nil then
                            attUpForAll[k2] = v2
                        else
                            attUpForAll[k2] = attUpForAll[k2] + v2
                        end
                    end
                end

                if skinCfg.spAttUp2 then
                    for k2,v2 in pairs(skinCfg.spAttUp2) do
                        if spAttUpAll[k2] == nil then
                            spAttUpAll[k2] = v2
                        else
                            spAttUpAll[k2] = spAttUpAll[k2] + v2
                        end
                    end
                end
            end
        end
    end
    return attUpForAll,spAttUpAll
end

-- 所有皮肤的总的拥有属性
function warAirShipVoApi:getTotalBuffDescStr()
    local descTb = {}
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    if attUpForAll then
        for k,v in pairs(attUpForAll) do
            local strTb = G_getBuffDesc(k,v,nil,{isSkillValueBuff=1})
            if strTb and SizeOfTable(strTb) > 0 then
                table.insert(descTb,{strTb[1], "*"..strTb[2]})
            end
        end
    end
    if spAttUpAll then
        for k,v in pairs(spAttUpAll) do
            local strTb = G_getBuffDesc(k,v)
            if strTb and SizeOfTable(strTb) > 0 then
                local str = "*"..strTb[2]
                if k == "talentSkill" or k == "skill" then
                    str = "+"..strTb[2]
                end
                table.insert(descTb, {strTb[1], str})
            end
        end
    end
    return descTb
end

-- 特殊的拥有属性加成
function warAirShipVoApi:getBuffValueByKey(buffName)
    local buffValue = 0
    if self:skinIsOpen(false) == true then
        local attUpForAll,spAttUpAll = self:getTotalAtt()
        if spAttUpAll and spAttUpAll[buffName] then
            buffValue = spAttUpAll[buffName]
        end
    end
    return buffValue
end

-- 一个皮肤对应飞艇的映射 -- {皮肤id:飞艇id}
function warAirShipVoApi:getSkinDressInfo(skinId)
    local map = {}
    local airshipInfo = self:getAllShipInfo()
    for k, v in pairs(airshipInfo) do
        if v.skinId and v.skinId ~= "" then
            map["s"..v.skinId] = v.sid 
        end
    end
    if skinId then
        if map["s"..skinId] then
            return map["s"..skinId]
        end
    else
        return map
    end
end

-- 飞艇装的是哪个皮肤 aId -- 飞艇id
function warAirShipVoApi:getSkinIdByAid(aId)
    local skinId
    local aInfo = self:getInfoByShipId(aId)
    if aInfo and aInfo.skinId and aInfo.skinId ~= "" then
        skinId = aInfo.skinId
    end

    return skinId
end

--根据皮肤id获得该皮肤相关数据>0(过期时间),0(永久)
function warAirShipVoApi:getSkinDataById(skinId)
    if skinId and self.ownSkinIdTb then
        return self.ownSkinIdTb[tostring(skinId)]
    end
    return nil
end

function warAirShipVoApi:getPropList(skinId)
    local temp = {}
    local temp1 = {}        --去重
    local skinCfg = self:getSkinCfg(skinId)
    if skinCfg then
        local useDays = skinCfg.days
        local useProps = skinCfg.itemId
        for key, value in pairs(useDays) do
            local p = {}
            p[useProps[key]] = 1
            local state = -1  --未拥有
            local propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(useProps[key]))) or 0
            if propNum > 0 then
                state = 1     --已经拥有
            end
            if not temp1[value] then
                temp1[value] = value
                temp[#temp + 1] = {pro = {p = p},day = value,state = state,propId = useProps[key]}
            end
        end
    end
    table.sort(temp,function(t1,t2)
        return t1.day < t2.day
    end)
    return temp
end

--使用道具获得新皮肤
function warAirShipVoApi:changeSkinByUseProp(skinId,propId,callback,layerNum)
    if skinId and propId then
        local propNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propId))) or 0
        if propNum <= 0 then--道具不足
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noenough_prop1"),30)
            do return end
        end
        -- 使用皮肤类道具
        if propCfg[propId].useGetAirshipSkin == nil then
            do return end
        end

        -- 准备使用的装扮id
        local useSkinId = propCfg[propId].useGetAirshipSkin.id
        local function usePropsCallback()
            local function callbackUseProc(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    --统计使用物品
                    statisticsHelper:useItem(propId,1)
                    local str = getlocal("use_prop_success",{getlocal(propCfg[propId].name)})
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
                    if sData and sData.data then
                        if sData.data.reward then
                            local reward=FormatItem(sData.data.reward,false)
                            G_showRewardTip(reward)
                        end
                        if sData.data.userairship then
                            self:initData(sData.data.userairship)
                        end
                    end
                    if callback then
                        callback()
                    end
                end
            end
            socketHelper:useProc(tonumber(RemoveFirstChar(propId)),nil,callbackUseProc)
        end
        usePropsCallback()
    end
end

-- 使用皮肤 oType -- 1 卸载 其他的是使用
function warAirShipVoApi:changeSkin(airShipId, skinId, oType, callback)
    local function changeCallBack(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            self:initData(sData.data.userairship)
            if callback then
                callback()
            end
        end
    end
    socketHelper:airship_changeSkin(airShipId, skinId, oType, changeCallBack)
end

-- 皮肤界面
function warAirShipVoApi:getSkinDialog(callFun, layerNum)
    require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipSkinDialog"
    local td=warAirShipSkinDialog:new(callFun)
    local tbArr={}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("asSkin_title"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 皮肤属性汇总弹板
function warAirShipVoApi:showSkinAttSD(layerNum, ownBuffList)
    require "luascript/script/game/scene/gamedialog//warAirShip/warAirShipSkinAttSD"
    local td = warAirShipSkinAttSD:new()
    local titleStr = getlocal("baseSkin_ownAtt")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 725, ownBuffList=ownBuffList, noTouch=true}
    td:init(params)
end
----------------------------- 飞艇皮肤 -----------------------------

