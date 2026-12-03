-- 幻海争锋地图，行军线层
acHhzfMapLineVo={}
function acHhzfMapLineVo:new(lineLayer, layerNum, mapUIVo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.lineLayer = lineLayer
    self.layerNum = layerNum
    self.mapUIVo = mapUIVo

    return nc
end

function acHhzfMapLineVo:dispose()
    for k, v in pairs(self.lineVoTb) do
        if v.line~=nil then
            v.line:removeFromParentAndCleanup(true)
            v.line = nil
        end
        if v.icon~=nil then
            v.icon:stopAllActions()
            v.icon:removeFromParentAndCleanup(true)
            v.icon = nil
        end
        self.lineVoTb[k] = nil
    end
    self.lineVoTb = {}
end

function acHhzfMapLineVo:initLine()
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    
    self.waitVoTb = {}
    self.lineVoTb = vo.lines
    for k,v in pairs(self.lineVoTb) do
        self:addOneTroopLine(v)
    end
end

-- 自己是绿色，别人是白色，打自己的是红色
function acHhzfMapLineVo:getTroopLineColor(troopVo)
    local lineUid = troopVo.uid
    local lineOid = troopVo.oid
    local lineType = troopVo.type
    local vo = acHhzfVoApi:getAcVo()
    local retColor
    if lineUid==playerVoApi:getUid() then
        retColor = G_ColorEquipGreen
    elseif lineOid==playerVoApi:getUid() and (lineType==0 or lineType==1) then
        retColor = G_ColorRedFlower
    else
        retColor = G_ColorWhite
    end
    return retColor
end

-- 检查行军线是否在屏幕内
function acHhzfMapLineVo:checkLine(sx, sy, ex, ey)
    local mapCellVo = acHhzfVoApi:getMapCellVo()
    return mapCellVo:checkLine(sx, sy, ex, ey)
end

-- 地图移动后删减不在屏幕内的
function acHhzfMapLineVo:mapMoveCheck()
    for k, v in pairs(self.lineVoTb) do
        if v.base and v.targetid then
            local needShow = self:checkLine(v.base[1], v.base[2], v.targetid[1], v.targetid[2])
            if v.line and needShow==false then
                self:removeOneLine(v.lid, true)
            elseif v.line==nil and needShow==true then
                self:addOneTroopLine(v)
            end
        end
    end
end

function acHhzfMapLineVo:addOneTroopLine(troopVo)
    if self:checkLine(troopVo.base[1], troopVo.base[2], troopVo.targetid[1], troopVo.targetid[2])==false then
        do return end
    end
    local cw = acHhzfFightVoApi.cellW
    local ch = acHhzfFightVoApi.cellH
    local startPoint = ccp(troopVo.base[1]*cw-cw*0.5, troopVo.base[2]*ch-ch*0.5)
    local endPoint = ccp(troopVo.targetid[1]*cw-cw*0.5, troopVo.targetid[2]*ch-ch*0.5)
    local tankLineSp = LineSprite:create("boatImage/pressedPkg/tank_slot_line.png")
    tankLineSp:setColor(self:getTroopLineColor(troopVo))
    tankLineSp:setSpeed(0.13)
    self.lineLayer:addChild(tankLineSp,6)
    tankLineSp:setLine(startPoint,endPoint)

    local tx,ty = acHhzfVoApi:getGoToPos(troopVo)
    local troopIconType,iconFlipX = unionDrillVoApi:getTroopIconPic(startPoint.x,startPoint.y,endPoint.x,endPoint.y)
    -- 图标背景
    local shipIconSp,iconName
    local usemSkinId = troopVo.skin
    if usemSkinId and G_checkSwitchOpen("tradeWorldSkinSwitch") then
        local directId = tradeWarVoApi:getWorldMapDirectId(startPoint, endPoint)
        shipIconSp,iconName = tradeWarVoApi:getWorldSkinSp(usemSkinId,directId)
        shipIconSp:setAnchorPoint(ccp(0.5,0.5))
        shipIconSp:setPosition(tx,ty)
        self.lineLayer:addChild(shipIconSp,6)
    else
        iconName = "unionDrill_troopIcon"..troopIconType..".png"
        shipIconSp = CCSprite:createWithSpriteFrameName(iconName)
        shipIconSp:setAnchorPoint(ccp(0.5,0.5))
        shipIconSp:setPosition(tx,ty)
        shipIconSp:setFlipX(iconFlipX)
        self.lineLayer:addChild(shipIconSp,6)
    end
    local clkSp = nil
    local function clkFun(a,b,tag)
        print(a,b,tag)
        if troopVo.uid==playerVoApi:getUid() then
            self:showTroopInfo(troopVo)
        else
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData2(data)
                local nameStr = sData.data and sData.data.nickname
                local zid = sData.data and sData.data.zid
                if ret==true then
                    local bw = 136
                    local bh = 50
                    if shipIconSp then
                        local bbkgsp = tolua.cast(shipIconSp:getChildByTag(1202),"CCSprite")
                        if bbkgsp then
                            return
                        end
                        local bbkgsp = G_addScale9Sp(shipIconSp, ccp(G_getW(shipIconSp)*0.5, G_getH(shipIconSp)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bw, bh), {anchorCcp=ccp(0.5,1), tag=1202} )
                        G_addLb(bbkgsp, ccp(bw*0.5, bh*0.5+2), "s"..zid, 18, {anchorCcp=ccp(0.5, 0), fColor=G_ColorEquipBlue})
                        G_addLb(bbkgsp, ccp(bw*0.5, bh*0.5-2), nameStr, 18, {anchorCcp=ccp(0.5, 1)})
                        E_dealyFun(bbkgsp, 3, function()
                            if bbkgsp and clkSp then
                                bbkgsp:removeFromParentAndCleanup(true)
                                bbkgsp = nil
                            end
                        end)
                    end
                end
            end
            socketHelper2:seawarserver_getaum(realSwitchSubTab, troopVo.uid)
        end
    end
    clkSp = G_addSp(shipIconSp, ccp(0,0), iconName, {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=3, callFun=clkFun, tag=troopVo.lid, scale=1, opacity=1})
    if troopVo.line~=nil then
        troopVo.line:removeFromParentAndCleanup(true)
        troopVo.line = nil
    end
    if troopVo.icon~=nil then
        troopVo.icon:stopAllActions()
        troopVo.icon:removeFromParentAndCleanup(true)
        troopVo.icon = nil
    end
    -- 存储行军路线
    troopVo.line = tankLineSp
    -- 存储行军图标
    troopVo.icon = shipIconSp
end

function acHhzfMapLineVo:zhenChanFun(attacks)
    local tmpData = {}
    -- 第几支部队
    tmpData.stateStr = getlocal("ac_hhzf_fight_report_lb8", {attacks.bs and getlocal("ac_hhzf_fight_btn_lb2") or getlocal("ac_hhzf_fight_btn_lb1")})
    -- 第几支部队
    tmpData.cidStr = getlocal("ac_hhzf_fight_report_lb6", {attacks.cid})
    -- 目标地点
    tmpData.posStr = getlocal("ac_hhzf_fight_report_lb7", {attacks.targetid[1], attacks.targetid[2]})
    -- local cjTime = attacks.dist - attacks.st
    -- tmpData.timeStr = getlocal("ac_hhzf_fight_report_lb3", {G_formatActiveDate(cjTime)})
    tmpData.troop = attacks.troops

    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapTroopInfoSD"
    local td=acHhzfMapTroopInfoSD:new()
    td:init(self.layerNum+1,tmpData)
end

-- 在btnPopLayer显示货船操作气泡
function acHhzfMapLineVo:showTroopInfo(troopVo)
    local troopIcon = troopVo.icon
    if troopIcon==nil then
        return
    end

    if troopVo.timeLb then
        troopVo.timeLb:removeFromParentAndCleanup(true)
        troopVo.timeLb = nil
    end
    if troopVo.infoBkg then
        troopVo.infoBkg:stopAllActions()
        troopVo.infoBkg:removeFromParentAndCleanup(true)
        troopVo.infoBkg = nil
    end

    self.isShowBtnPopLayer = not self.isShowBtnPopLayer
    if self.isShowBtnPopLayer == false then
        return
    end

    troopVo.infoBkg = G_addSp(troopIcon, ccp(G_getW(troopIcon)*0.5, G_getH(troopIcon)*0.5), "ac_hhzf_map_info_fl.png", {noTouch = true, anchorCcp = ccp(0.5, 1)})
    troopVo.timeLb = G_addLb(troopVo.infoBkg, ccp(G_getW(troopVo.infoBkg)*0.5, 25), GetTimeStrForFleetSlot(troopVo.et - base.serverTime), 18, {anchorCcp=ccp(0.5, 0.5)})
    
    local btnClick = function(t1, t2, tag)
        local key,attacks = acHhzfVoApi:getTroopInfoByLine(troopVo)
        if key and attacks then
            if tag == 111 then
                self:zhenChanFun(attacks)
            elseif tag == 222 then
                if attacks.bs then
                    self.mapUIVo:speed_goBack(key)
                else
                    self.mapUIVo:speed_goOn(key)
                end
            end
        end
        -- 操作后隐藏气泡
        self:showTroopInfo(troopVo)
    end

    local infoBtn = G_addSp(troopVo.infoBkg, ccp(61, 35), "ac_hhzf_map_info_info.png", {
        anchorCcp = ccp(0.5, 0.5),
        callFun = btnClick,
        touchNum = -999, -- 比遮罩层优先级高
        tag = 111,
        scale = 0.75,
    })
    infoBtn:setTouchPriority(-999)

    local speedBtn = G_addSp(troopVo.infoBkg, ccp(201, 35), "ac_hhzf_map_info_speed.png", {
        anchorCcp = ccp(0.5, 0.5),
        callFun = btnClick,
        touchNum = -999, -- 比遮罩层优先级高
        tag = 222,
        scale = 0.75,
    })
    speedBtn:setTouchPriority(-999)

    E_dealyFun(troopVo.infoBkg, 3, function()
        if self.isShowBtnPopLayer==true and troopVo.infoBkg then
            self:showTroopInfo(troopVo)
        end
    end)
end

function acHhzfMapLineVo:updateAllTroopLine()
    if self.refreshLineFlag == true then
        do return end
    end
    self.refreshLineFlag = true

    if self.lineVoTb then
        for k, v in pairs(self.lineVoTb) do
            if v.line~=nil then
                v.line:removeFromParentAndCleanup(true)
                v.line = nil
            end
            if v.icon~=nil then
                v.icon:stopAllActions()
                v.icon:removeFromParentAndCleanup(true)
                v.icon = nil
            end
            self.lineVoTb[k] = nil
        end
    end

    self:initLine()
    self.refreshLineFlag = nil
end

function acHhzfMapLineVo:tick()
    local len = #self.lineVoTb
    for i = len, 1, -1 do
        local v = self.lineVoTb[i]
        local lastTime = v.et - base.serverTime
        if lastTime<=1 then
            self:removeOneLine(v.lid)
        elseif v.timeLb then
            v.timeLb:setString(GetTimeStrForFleetSlot(lastTime))
        end
    end
end

function acHhzfMapLineVo:fastTick(dt)
    if self.refreshLineFlag == true then
        do return end
    end
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()

    local voLen = SizeOfTable(self.lineVoTb)
    for i=voLen,1,-1 do
        local k = i
        local v = self.lineVoTb[i]
        if v.icon then
            local troopVo = v
            local serverTime = troopVo.serverTime or base.serverTime
            if base.serverTime~=math.floor(serverTime) then
                serverTime = base.serverTime
            else
                serverTime = serverTime + dt
            end
            troopVo.serverTime = serverTime

            if troopVo.et - serverTime>=0 then
                local tx,ty = acHhzfVoApi:getGoToPos(troopVo)
                if troopVo.icon and tx and ty then
                    troopVo.icon:setPosition(tx,ty)
                end
            else
                self:removeOneLine2(v)
                table.remove(self.lineVoTb, k, 1)
            end
        end
    end
end

function acHhzfMapLineVo:removeOneLine2(v)
    -- 找到了从新设置
    if v.line~=nil then
        v.line:removeFromParentAndCleanup(true)
        v.line = nil
    end
    if v.timeLb then
        v.timeLb:removeFromParentAndCleanup(true)
        v.timeLb = nil
    end
    if v.infoBkg then
        v.infoBkg:removeFromParentAndCleanup(true)
        v.infoBkg = nil
    end
    if v.icon~=nil then
        v.icon:removeFromParentAndCleanup(true)
        v.icon = nil
    end
end

function acHhzfMapLineVo:removeOneLine(lineId, noRemoveData)
    if self.lineVoTb then
        for k, v in pairs(self.lineVoTb) do
            if v.lid == lineId then
                -- 找到了从新设置
                self:removeOneLine2(v)
                if noRemoveData==nil then
                    table.remove(self.lineVoTb, k, 1)
                end
                return true
            end
        end
    end
    return false
end

-- 更新单个行军线
function acHhzfMapLineVo:updateOneTroopLine(newLineVo)
    if self.refreshLineFlag == true then
        table.insert(self.waitVoTb, newLineVo)
        do return end
    end
    self.refreshLineFlag = true
    local isFind = self:removeOneLine(newLineVo.lid)
    -- if isFind == false then
    --     local vo = acHhzfVoApi:getAcVo()
    --     vo.lines = vo.lines or {}
    --     table.insert(vo.lines, newLineVo)
    -- end

    table.insert(self.lineVoTb, newLineVo)
    self:addOneTroopLine(newLineVo)

    self.refreshLineFlag = nil
    if SizeOfTable(self.waitVoTb)>0 then
        self:updateOneTroopLine(table.remove(self.waitVoTb, 1, 1))
    end
end


