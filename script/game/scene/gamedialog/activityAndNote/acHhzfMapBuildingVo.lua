-- 幻海争锋地图，基地层
acHhzfMapBuildingVo={}
function acHhzfMapBuildingVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapDataVo"
    return nc
end

function acHhzfMapBuildingVo:dispose()
    if self.dropResPanel then
        self.dropResPanel:removeFromParentAndCleanup(true)
        self.dropResPanel = nil
    end
    self.reqing = false
    self.socketFlag = nil
    self.socketInfo = nil
    self.buildingTb = nil
    self.mapVoTb = {}
    self.waitTb = {}
    self.needWait = false
end

function acHhzfMapBuildingVo:initMap(mapVo, buildingLayer, layerNum, cellLayer, lineLayer)
    self.mapVo = mapVo
    self.buildingLayer = buildingLayer
    self.cellLayer = cellLayer
    self.lineLayer = lineLayer
    self.mapVoTb = {}
    self.layerNum = layerNum
    self.waitTb = {}
    self.needWait = false
end

function acHhzfMapBuildingVo:showDropResPanel(vo)
    local tagKey = vo.tagKey
    local info = vo.info
    if self.dropResPanel then
        self.dropResPanel:removeFromParentAndCleanup(true)
        self.dropResPanel = nil
    end
    self.dropResPanel = G_addScale9Sp(self.lineLayer, ccp(0, 0), "ac_hhzf_panel_bkg.png", CCRect(160, 45, 1, 1), CCSizeMake(220, 140), {anchorCcp=ccp(0.5,0), childNum=999999})
    local dw = G_getW(self.dropResPanel)
    local dh = G_getH(self.dropResPanel)
    G_addWrapLb(self.dropResPanel, ccp(0, dh-20), getlocal("ac_hhzf_map_fight_drop_res_title"), G_getLS(20,18), G_getW(self.dropResPanel), {anchorCcp=ccp(0, 0.5), lbType="center"})
    local function dropFun()
        vo:showBuildingDropResSd_type2_3()
        self:hideDropResPanel()
    end

    local btn_island = G_addSp(self.dropResPanel, ccp(dw*0.5, 55), "ac_hhzf_fight_btn_panel.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum+1, touchNum=10, callFun=dropFun})
    local lb_island = G_addWrapLb(btn_island, ccp(0, G_getH(btn_island)*0.5), getlocal("ac_hhzf_map_fight_drop_res_btn", {SizeOfTable(info.dropRes),3}), G_getLS(20,18), G_getW(btn_island), {anchorCcp=ccp(0, 0.5), lbType="center"})

    local function showIslandFun()
        vo:showBuildingInfoSd_type2_3()
        self:hideDropResPanel()
    end
    local btn_drop = G_addSp(self.dropResPanel, ccp(dw*0.5, 10), "ac_hhzf_fight_btn_panel.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum+1, touchNum=10, callFun=showIslandFun})
    local lb_drop = G_addWrapLb(btn_drop, ccp(0, G_getH(btn_drop)*0.5), getlocal("ac_hhzf_map_islane_"..info.type), G_getLS(20,18), G_getW(btn_drop), {anchorCcp=ccp(0, 0.5), lbType="center"})

    local pos = ccp(info.x*self.mapVo.cw-self.mapVo.cw*0.5, info.y*self.mapVo.ch-self.mapVo.ch*0.5)
    self.dropResPanel:setPosition(pos)
    self.dropResPanel:setTag(tagKey)
end

function acHhzfMapBuildingVo:hideDropResPanel()
    if self.dropResPanel then
        self.dropResPanel:setVisible(false)
        self.dropResPanel:setPositionX(9999)
    end
end

-- 更新地图数据 
function acHhzfMapBuildingVo:refreshMap2(dataTb)
    local dropResPanelTag = self.dropResPanel and self.dropResPanel:getTag() or -1
    local saveKey = acHhzfVoApi:getFightVoApi():getKeyById(dataTb.id)
    print("刷新地图数据2..", saveKey)
    self.mapVoTb[saveKey]:updateUI2(dataTb)
    if dropResPanelTag == self.mapVoTb[saveKey].tagKey then
        self:hideDropResPanel()
    end
end

-- 更新地图数据 
function acHhzfMapBuildingVo:refreshMap(dataTb, isAll)
    print("刷新地图数据..", isAll, self.needWait)
    if self.needWait==true then
        table.insert(self.waitTb, dataTb)
        do return end
    end
    self.needWait=true
    local dropResPanelTag = self.dropResPanel and self.dropResPanel:getTag() or -1
    for k, v in pairs(dataTb) do
        if tonumber(v[2])~=0 and tonumber(v[3])~=0 then
            local saveKey = nil
            saveKey = v.findKey or v[2].."-"..v[3]
            if self.mapVoTb[saveKey] == nil then
                self.mapVoTb[saveKey] = acHhzfMapDataVo:new(v, self.buildingLayer, self.layerNum, self.cellLayer, function(vo) self:showDropResPanel(vo) end)
            else
                if isAll==nil and v.findKey then
                    self.mapVoTb[saveKey]:updateUI2(v)
                else
                    self.mapVoTb[saveKey]:updateUI(v)
                end
            end
            self.mapVoTb[saveKey].isChange = true
            if dropResPanelTag == self.mapVoTb[saveKey].tagKey then
                self:hideDropResPanel()
            end
        end
    end
    for k,v in pairs(self.mapVoTb) do
        if isAll==nil then
            v.isChange=true --如果不是刷全部地图，就不做处理
        end
        if v.isChange==nil then
            v:dispose()
            v = nil
            self.mapVoTb[k] = nil
        else
            v.isChange = nil
        end
    end
    self.needWait=false
    if SizeOfTable(self.needWait)>0 then
        self:updateData(table.remove(self.waitTb, 1, 1))
    end
end

function acHhzfMapBuildingVo:tick()
    -- 检查所有临时地块，到时间自动消失
    local len = SizeOfTable(self.mapVoTb)
    for key,v in pairs(self.mapVoTb) do
        if v.info and v.info.type==5 and v.info.protect and base.serverTime>v.info.protect then
            print("删除了", v.info.x, v.info.y, v.info.protect, base.serverTime)
            self.mapVoTb[key]:dispose()
            self.mapVoTb[key]=nil
        end
    end
end

-- 移除地块
function acHhzfMapBuildingVo:removeCell(remKey)
    for k, v in pairs(self.mapVoTb) do
        if k == remKey then
            if self.mapVoTb[remKey] then
                self.mapVoTb[remKey]:dispose()
                self.mapVoTb[remKey] = nil
                print("移除了..", remKey)
            end
            return
        end
    end
end

-- -- 搬家 A移动到B，A数据清空，B数据用A覆盖并刷新
-- function acHhzfMapBuildingVo:baseMove(oldKey, newKey)
--     print("搬家...", oldKey, newKey, self.mapVoTb[newKey])
--     for k, v in pairs(self.mapVoTb) do
--         print("fff...", k, oldKey)
--         if k == oldKey then
--             -- 如果要搬家的地方有东西，说明数据不对了，重新刷下地图
--             if self.mapVoTb[newKey] then
--                 local vo = acHhzfVoApi:getAcVo()
--                 acHhzfVoApi:checkMove(vo.x, vo.y)
--                 return
--             end
--             self.mapVoTb[newKey] = v
--             self.mapVoTb[newKey]:baseMove()
--             self.mapVoTb[oldKey] = nil
--             return
--         end
--     end
-- end

-- 检查是否未开始战斗
function acHhzfMapBuildingVo:checkFightNoStart()
    local fightState = acHhzfVoApi:curFightState()
    if fightState==2 then --距离战斗开始
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_fight_no_start_tips"),30)
        return true
    end
    return false
end

function acHhzfMapBuildingVo:isWC(xIdx, yIdx)
    local centerAllTb = acHhzfVoApi:getCfg().centerAll
    for k,v in pairs(centerAllTb) do
        if v[1]==xIdx and v[2]==yIdx then
            return true
        end
    end
end

function acHhzfMapBuildingVo:clkFun(xIdx, yIdx)
    self:hideDropResPanel()
    if self:checkFightNoStart() or xIdx<1 or yIdx<1 then
        return
    end
    if self:isWC(xIdx, yIdx) then
        local centerTb = acHhzfVoApi:getCfg().center
        xIdx = centerTb[1]
        yIdx = centerTb[2]
    end
    local getKey = xIdx.."-"..yIdx
    local mapVo = self.mapVoTb[getKey]
    if mapVo then
        mapVo:clkFun()
    else
        -- 点击了空地
        if xIdx<0 or xIdx>49 or yIdx<0 or yIdx>49 then
        else
            self:showSelectedArea(xIdx, yIdx, xIdx*self.mapVo.cw, yIdx*self.mapVo.ch)
        end
    end
end

function acHhzfMapBuildingVo:showSelectedArea(xIdx, yIdx, px, py)
    if G_checkClickEnable() == false then
        do return end
    end
    base.setWaitTime = G_getCurDeviceMillTime()
    base:setWait()
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    local moveCd = vo.ast + cfg.useMoveLimit - base.serverTime
    if moveCd>0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_fight_tip7"),30)
        base:cancleWait()
        return
    end
    local needNum = acHhzfVoApi:getNeedMoveNum("b2")
    local hasNum = vo.props and vo.props.p2 or 0
    -- if hasNum<needNum then
    --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_fight_item_no_have", {getlocal("ac_hhzf_item_name_p2")}),30)
    --     base:cancleWait()
    --     return
    -- end
    local function clickAreaHandler()
    end
    local selectSp = LuaCCScale9Sprite:createWithSpriteFrameName("world_select_area.png", CCRect(28, 28, 2, 2), clickAreaHandler)
    selectSp:setAnchorPoint(ccp(0.5, 0.5))
    selectSp:setTouchPriority(5)
    selectSp:setOpacity(0)
    selectSp:setIsSallow(false)
    selectSp:setPosition(px-self.mapVo.cw*0.5, py-self.mapVo.ch*0.5)
    selectSp:setContentSize(CCSizeMake(150, 80))
    self.buildingLayer:addChild(selectSp, 10)
    
    -- 按钮点击加粒子特效
    local moveParticleS = CCParticleSystemQuad:create("public/btnParticle/worldMoveParticle.plist")
    moveParticleS.positionType = kCCPositionTypeFree
    moveParticleS:setScale(1.6)
    moveParticleS:setPosition(px-self.mapVo.cw*0.5, py-self.mapVo.ch*0.5-5)
    moveParticleS:setAutoRemoveOnFinish(true) -- 自动移除
    self.buildingLayer:addChild(moveParticleS, 10)
    
    local function callBack() --弹出移岛确认对话框(指定移岛位置)
        base:cancleWait()
        selectSp:removeFromParentAndCleanup(true)
        selectSp = nil
        local  descStr = getlocal("ac_hhzf_move_island_tip", {needNum,getlocal("ac_hhzf_item_name_p2"), xIdx, yIdx})
        if needNum<=0 then
            descStr = getlocal("ac_hhzf_fight_move_tips_free", {xIdx, yIdx})
        end

        -- local needNum = acHhzfVoApi:getNeedMoveNum("b2")
        -- local hasNum = acHhzfVoApi:getPropNumById("p2")
        -- if hasNum<needNum then
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30104"),30)
        --     return
        -- end
        
        local function callBack()
            --向后台发送请求
            local function baseChangeCallback(fn, data)
                local ret,sData=base:checkServerData2(data)
                if ret==true and sData.data then
                    acHhzfVoApi:getFightVoApi().moveTs = base.serverTime
                    acHhzfVoApi:updateSpecialData(sData.data)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_fight_move_success"),30)

                    local vo = acHhzfVoApi:getAcVo()
                    acHhzfVoApi:checkMove(vo.x, vo.y)
                    -- self:moveBuilding(vo.x.."-"..vo.y, baseMoveVoApi:getUseMoveId())
                    acHhzfVoApi:getFightVoApi():setMoveEff(vo.x.."-"..vo.y, baseMoveVoApi:getUseMoveId())
                    -- local myId = vo.x*50+vo.y
                    -- local tb = {
                    --         NEW={
                    --             {
                    --                 myId-2,myId-1,myId+1,myId+2
                    --             },1,1
                    --         }
                    --     }
                    -- print("fjdsfjewfdsofds")
                    -- G_dayin(tb)
                    -- acHhzfVoApi:getFightVoApi():messagePush(tb)
                end
            end
            local attack = acHhzfVoApi:getAcVo().attack or {}
            if SizeOfTable(attack) > 0 then
                smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("randomMoveIslandError1"), nil, self.layerNum+1)
            else
                socketHelper2:seawarserver_basemove(baseChangeCallback, xIdx, yIdx)
            end
        end
        acHhzfVoApi:showMoveSD(self.layerNum+1, "p2", descStr, needNum, callBack)
        -- smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), callBack, getlocal("dialog_title_prompt"), descStr, nil, self.layerNum+1)
    end
    local fadeOut = CCFadeTo:create(0.5, 100)
    local fadeIn = CCFadeTo:create(0.5, 255)
    local delayTime = CCDelayTime:create(0.5)
    local callFunc = CCCallFunc:create(callBack)
    local arr = CCArray:create()
    arr:addObject(delayTime)
    arr:addObject(fadeIn)
    arr:addObject(fadeOut)
    arr:addObject(callFunc)
    local seq = CCSequence:create(arr)
    selectSp:runAction(seq)
end

function acHhzfMapBuildingVo:moveBuilding(newKey, moveEffId)
    print("move....", newKey, moveEffId)
    if self.mapVoTb and self.mapVoTb[newKey] then
        local baseSp = self.mapVoTb[newKey].baseSp
        if baseSp and not tolua.isnull(baseSp) then
            baseSp:setVisible(false)
            baseMoveVoApi:playBaseMoveEffect(baseSp, moveEffId, 2, function()
                if baseSp and not tolua.isnull(baseSp) then
                    baseSp:setVisible(true)
                end
            end)
        end
    end
end

-- function acHhzfMapBuildingVo:moveBuilding(oldx, oldy, newData, moveEffId)
--     local vo = acHhzfVoApi:getAcVo()
--     local newx = newData.x
--     local newy = newData.y
--     local newUid = newData.oid
--     local newVoId = newData.voId
--     local oldKey = oldx.."-"..oldy
--     local newKey = newx.."-"..newy
--     local oldVo = self.mapVoTb[oldKey]
--     local newVo = self.mapVoTb[newKey]
--     vo.x = newx
--     vo.y = newy
--     if newVo then
--         newVo:dispose()
--     end
--     local showFist = false
--     if oldVo and oldVo.info and oldVo.info.oid==newUid then
--         print("如果家还在旧地址，迁移给新的")
--         self.mapVoTb[newKey] = oldVo
--         self.mapVoTb[oldKey] = nil
--         self.mapVoTb[newKey].info.x = newx
--         self.mapVoTb[newKey].info.y = newy
--         self.mapVoTb[newKey].info.voId = newVoId
--         showFist = true --能看到旧家，需要显示上天特效
--     else
--         print("如果旧家不在了，就不处理旧的了，防止是刷新矿，别人搬家之类的")
--         self:updateData({newData})
--     end
--     self.mapVoTb[newKey]:setBaseSpPos(newx, newy)

--     -- local baseSp = self.mapVoTb[newKey].baseSp
--     -- if showFist then
--     --     baseMoveVoApi:playBaseMoveEffect(baseSp, moveEffId, 1, function()
--     --         if self.mapVoTb[newKey] then
--     --             self.mapVoTb[newKey]:setBaseSpPos(newx, newy)
--     --             baseMoveVoApi:playBaseMoveEffect(baseSp, moveEffId, 2, function() end)
--     --         end
--     --     end)
--     -- else
--     --     self.mapVoTb[newKey]:setBaseSpPos(newx, newy)
--     --     baseMoveVoApi:playBaseMoveEffect(baseSp, moveEffId, 2, function() end)
--     -- end
-- end
