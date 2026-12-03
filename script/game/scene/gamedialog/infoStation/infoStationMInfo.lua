infoStationMInfo = smallDialog:new()
function infoStationMInfo:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 460
    nc.thisH = 380

    require "luascript/script/config/gameconfig/towerDefenceStationCfg"
    return nc
end


function infoStationMInfo:dispose()
    G_rp("public/infoStation")
    G_rp("public/armyUniform/armyUniformImage")
    self.thisW = nil
    self.thisH = nil
end

function infoStationMInfo:init(layerNum, infoIdx, island, refreshFun, isYzrqBoss)
    G_ap("public/infoStation")
    G_ap("public/armyUniform/armyUniformImage")
    self.layerNum = layerNum

    self.isYzrqBoss = isYzrqBoss
    local vo=infoStationVoApi:getVo()
    self.infoIdx=infoIdx
    self.cfg=vo.rinfo[infoIdx]
    if isYzrqBoss == true then
        self.cfg = vo.yinfo[infoIdx]
    end
    self.island=island
    self.refreshFun=refreshFun

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    local quality=self.cfg[2][6]
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("infoStation_pb"..quality..".png", CCRect(460, 50, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("infoStation_infotitle"..self.cfg[2][1]), 24)
    titleLb:setAnchorPoint(ccp(0, 0.5))
    titleLb:setPosition(180, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setScale(1.1)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-G_getW(closeBtnItem)-22,self.thisH-G_getH(closeBtnItem)-8))
    self.bgLayer:addChild(self.closeBtn)
    
    self:initTableView()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

function infoStationMInfo:eventHandlerBtns(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        return 1
   elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(math.max(#self.rdTb*100, self.thisW-20),80)
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        
        local itemW1=80
        local midW1=20
        local len1=#self.rdTb
        local sx=G_getCenterSx(self.thisW-20, itemW1, len1, midW1)
        if #self.rdTb*100>self.thisW-20 then
            sx=50
        end
        for k,v in pairs(self.rdTb) do
            if v.type=="hylb" and k==(self.extraRNum+1) then
                G_addSp(cell, ccp(sx+(k-1)*(itemW1+midW1)-10, 40), G_iconBkg_new_tb[tonumber(RemoveFirstChar(v.key))], {anchorCcp=ccp(0.5,0.5), scale=0.8}) 
            end
            local icon,scale,numLabel=G_addItem(cell, self.layerNum, ccp(sx+(k-1)*(itemW1+midW1)-10, 0), itemW1, v, {anchorCcp=ccp(0.5,0), isShowNum=true, touchNum=4, callFun=checkTvScroll})
            if v.type=="aum" and v.eType=="u" then
                numLabel:setPositionX(G_getPx(numLabel)-40)
            end

            if k <= self.extraRNum then -- 额外获得的标志
                local extraBg = G_addSp(cell, ccp(icon:getPositionX()-itemW1/2, icon:getPositionY()+itemW1), "itemSmark_1.png", {anchorCcp=ccp(0, 1), childNum=2})
                local lb = G_addLb(extraBg, ccp(20,35), getlocal("ac_qhpd_lb1"), G_getLS(18,16), {anchorCcp=ccp(0.5,0.5)})
                lb:setRotation(-45)
            end
        end
        
        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function infoStationMInfo:initTableView()
    local vo=infoStationVoApi:getVo()

    local cfg=self.cfg
    local isOver=cfg[1]==1
    local cType=cfg[2][1] --1小怪 2宝藏 3小游戏 4集结 5异种入侵活动产出
    local npcId=cfg[2][2]
    local posTb=cfg[2][3] --pos
    local quality=cfg[2][6]
    local rdTb={}--cfg[2][9] --award
    local isDrawEd=cfg[3]==1 --是否领取过奖励 0未领取 1已领取
    local rdPoolTb=cfg[2][11] or {}
    self.rdTb = rdTb--FormatItem(rdTb)

    -- 异种入侵活动特殊奖励
    local vo_yzrq = activityVoApi:getActivityVo("yzrq")
    self.extraRNum = 0
    if vo_yzrq and activityVoApi:isStart(vo_yzrq) then
        local baseReward = acYzrqVoApi:getAcCfg("OReward")
        if cType == 5 then
            baseReward = acYzrqVoApi:getAcCfg("RReward")           
        end

        local addReward
        if acYzrqVoApi:checkPriUnlock() == true then
            addReward = acYzrqVoApi:getAcCfg("EReward")
        end

        local tempTb = FormatItem(baseReward, nil, true)
        local addFormat = {}
        if addReward then
            addFormat = FormatItem(addReward, nil, true)
        end

        for k, v in pairs(addFormat) do
            local isExist = false
            for kk, vv in pairs(tempTb) do
                if vv.type == v.type and vv.key == v.key then
                    isExist = true
                    tempTb[kk].num = tempTb[kk].num + v.num
                    do break end
                end
            end
            if isExist == false then
                table.insert(tempTb, v)
            end
        end

        for k, v in pairs(tempTb) do
            table.insert(self.rdTb, v)
        end

        -- if cType ~= 5 then
            self.extraRNum = #tempTb       
        -- end
    end

    if cType==4 then
        local item={}
        item["hylb"]={}
        item["hylb"]["n"..quality]=1
        item=FormatItem(item)[1]
        table.insert(self.rdTb, item)
    end
    for m,n in pairs(rdPoolTb) do
        for k,v in pairs(infoStationCfg) do    
            if k==n then
                local rtb=FormatItem(v, true, true)
                for k2,v2 in pairs(rtb) do
                    table.insert(self.rdTb, v2)
                end
            end
        end
    end
    local vo1=activityVoApi:getActivityVo("qcbs")
    if vo1 ~= nil and vo1.acCfg ~= nil and vo1.st and vo1.st < base.serverTime and vo1.et and vo1.et - base.serverTime > 86400 then
        local frag = FormatItem(vo1.acCfg.frag)
        for k,v in pairs(frag) do
            table.insert(self.rdTb,1,v)
        end
    end

    local iconBig = G_addSp(self.bgLayer, ccp(-80, self.thisH+50), "infoStation_icon"..cType..".png", {anchorCcp=ccp(0,1)})
    local posY = self.thisH-80
    if cType==3 then
        posY = self.thisH-70
        local cid=towerDefenceStationCfg.levelList[self.cfg[2][2]].level
        local fColor = nil
        local str = getlocal("towerDefenceMapName_"..cid)
        if infoStationVoApi:checkGameCanSkip(npcId)==true then
            fColor = ccc3(61,189,106)
            str = str .. getlocal("towerDefenceMapPass1")
        else
            fColor = ccc3(168,168,168)
            str = str .. getlocal("towerDefenceMapPass2")
        end
        G_addLb(self.bgLayer, ccp(180, posY), str, G_getLS(20,16), {fColor=fColor,anchorCcp=ccp(0,0.5)})
        posY = posY - 40
    elseif cType == 5 then
        iconBig:setPosition(-20, self.thisH+30)
    end
    local lb1=G_addLb(self.bgLayer, ccp(180, posY), getlocal("infoStation_mInfo_sl"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    G_addLb(self.bgLayer, ccp(G_getPx(lb1)+G_getW(lb1), posY), getlocal("infoStation_quality"..quality), G_getLS(20,16), {anchorCcp=ccp(0,0.5), fColor=G_ColorAiTb2[quality]})
    posY = posY - 40
    G_addLb(self.bgLayer, ccp(180, posY), getlocal("infoStation_qbzqd", {vo.alv}), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    
    G_addScale9Sp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-200), "infoStation_bkg5.png", CCRect(12, 12, 1, 1), CCSizeMake(self.thisW-10, 28), {anchorCcp=ccp(0.5,0.5)} )  
    local gainStr = getlocal("infoStation_mInfo_knhd")
    if cType == 5 then
        gainStr = getlocal("ac_yzrq_gain")
    end
    G_addLb(self.bgLayer, ccp(self.thisW*0.5, self.thisH-200), gainStr, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    local function callbackBtn( ... )
        return self:eventHandlerBtns(...)
    end
    local hdBtn= LuaEventHandler:createHandler(callbackBtn)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hdBtn,CCSizeMake(self.thisW-20,80),nil)
    self.tv:setPosition(ccp(10, self.thisH-300))
    if #self.rdTb>4 then
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    end
    self.bgLayer:addChild(self.tv)
    

    local function attFun()
        
        if cType == 4 then
            local function showCallBack()
                self:close()
            end
            if armyGatherVoApi:checkCanGather(self.island.type) == true then
                armyGatherVoApi:showAttackEditTroopsDialog(self.layerNum+1,self.island,true,showCallBack)
            end
        else
            self:close()

            require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
            local td = tankAttackDialog:new(self.island.type, self.island, 4)
            local tbArr = {getlocal("AEFFighting"), getlocal("dispatchCard"), getlocal("repair")}
            local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("AEFFighting"), true, 7)
            sceneGame:addChild(dialog, 4)
        end
    end
    local function gotoFun()
        self:close()
        G_closeAllCommonDialog()

        if cType==3 then
            local cid=towerDefenceStationCfg.levelList[self.cfg[2][2]].level
            infoStationVoApi:gotoTower(3, cid, self.infoIdx, self.cfg[2][2])
        else
            if mainUI:changeToWorld()==true then
                local posTb=self.cfg[2][3]
                worldScene:focus(posTb[1], posTb[2])
                local function callFun()
                    worldScene:setInfoStationGoFightFun(nil)
                    local baseVo = worldBaseVoApi:getBaseVo(posTb[1], posTb[2])
                    if baseVo and (baseVo.type==G_landType_infoStation_t1 or baseVo.type==G_landType_infoStation_t2 or baseVo.type==G_landType_infoStation_t3 or baseVo.type==G_landType_infoStation_t4) then
                        worldScene:clickIslandHandler(baseVo)
                    end
                end
                local baseVo = worldBaseVoApi:getBaseVo(posTb[1], posTb[2])
                if baseVo and (baseVo.type==G_landType_infoStation_t1 or baseVo.type==G_landType_infoStation_t2 or baseVo.type==G_landType_infoStation_t3 or baseVo.type==G_landType_infoStation_t4) then
                    worldScene:clickIslandHandler(baseVo)
                else
                    worldScene:setInfoStationGoFightFun(callFun)
                end
                
            end
        end
    end
    local function drawFun()
        self:close()
        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            -- print("fjdslfjdlsfjlds", ret, sData.data.infostation)
            if ret==true then
                if sData.data.infostation~=nil then
                    local vo=infoStationVoApi:getVo()
                    vo:updateData(sData.data.infostation)
                    FormatItem2(sData.data.reward, true, true)
                    if self.refreshFun then
                        self.refreshFun()
                    end
                end
            end
        end
        if cType == 5 and acYzrqVoApi then -- 异种入侵单独处理
            socketHelper:yzrq_getrwd(onRequestEnd, self.infoIdx)
        else
            socketHelper:infostation_getrwd(self.infoIdx, onRequestEnd)
        end
    end

    if isOver==true then
        local enabled=isDrawEd==false
        G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, 10), getlocal("daily_scene_get"), "newUI_btn3.png","newUI_btn3.png", drawFun, {anchorCcp=ccp(0.5,0), enabled=enabled})
    elseif self.island then
        local btnStr=getlocal("infoStation_mInfo_att_"..cType)
        G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, 10), btnStr, "newUI_btn2.png","newUI_btn2.png", attFun, {anchorCcp=ccp(0.5,0)})
        -- self:initRefreshBtn()
    else
        if cType ~= 5 then -- 5 异种入侵活动的特殊类型
            self:initRefreshBtn()
        end
        local btnStr=cType==3 and getlocal("infoStation_mInfo_att_3") or getlocal("activity_heartOfIron_goto")
        G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, 10), btnStr, "newUI_btn2.png","newUI_btn2.png", gotoFun, {anchorCcp=ccp(0.5,0)})
        if cType==3 then
            local function skipHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if infoStationVoApi:checkGameCanSkip(npcId) == false then
                    local cid=towerDefenceStationCfg.levelList[self.cfg[2][2]].level
                    local str = getlocal("towerDefenceMapName_"..cid)
                    G_showTipsDialog(getlocal("infoStation_skipGamePrompt",{str}))
                    do return end
                end
                local function requestCallBack()
                    if self.refreshFun then
                        self.refreshFun()
                    end
                    self:close()
                end
                infoStationVoApi:requestGameEnd(self.infoIdx,requestCallBack)
            end
            local skipItem = G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.51+113, 35), nil, "newUI_btn_skip.png","newUI_btn_skip.png", skipHandler, {scale=0.79, useBtn6=true, anchorCcp=ccp(0.5,0.5)})
        end
    end
end

function infoStationMInfo:initRefreshBtn()
    local vo=infoStationVoApi:getVo()
    local costIdx=1
    if vo.retask and vo.retask[2] and G_isToday(vo.retask[2])==true then
        costIdx=vo.retask[1]+1
    end
    costIdx=math.min(#infoStationCfg.refreshGem, costIdx)
    local costNum=infoStationCfg.refreshGem[costIdx]

    local function refreshFun()
        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.infostation~=nil then
                    -- 刷新地图数据 删除旧坐标的信息
                    if self.cfg and self.cfg[2] and self.cfg[2][1] and self.cfg[2][3] and self.cfg[2][3][1] and self.cfg[2][1]~=3 then
                        local bx=self.cfg[2][3][1]
                        local by=self.cfg[2][3][2]
                        eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=bx ,y=by}})
                    end
                    playerVoApi:setGems(playerVoApi:getGems()-costNum)
                    -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jhsr_lb7"),30)
                    local vo=infoStationVoApi:getVo()
                    vo:updateData(sData.data.infostation)

                    local cfg=vo.rinfo[self.infoIdx]
                    -- 刷新地图数据 刷出新坐标的信息
                    if cfg and cfg[2] and cfg[2][1] and cfg[2][3] and cfg[2][3][1] and cfg[2][1]~=3 then
                        local bx=cfg[2][3][1]
                        local by=cfg[2][3][2]
                        eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=bx ,y=by}})
                    end

                    if self.refreshFun then
                        self.refreshFun()
                    end
                    self:close()
                end
            end
        end
        local function callFun()
            socketHelper:infostation_retask(self.infoIdx, onRequestEnd)
        end
        G_checkGem(costNum,getlocal("infostation_tips1",{costNum, vo.retask[1] or 0}),self.layerNum,callFun)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.51+170, 35), "", "ac_common_refresh.png","ac_common_refresh.png", refreshFun, {useBtn6=true, anchorCcp=ccp(0.5,0.5), scale=0.6})
end


