acYlcTaskSD = smallDialog:new()
function acYlcTaskSD:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 460
    nc.thisH = 380

    return nc
end


function acYlcTaskSD:dispose()
    G_rp("public/infoStation")
    G_rp("public/acYlc/acYlc")
    self.thisW = nil
    self.thisH = nil
end

function acYlcTaskSD:init(layerNum,taskData,onlyAttack,island,callBack)
    G_ap("public/infoStation")
    G_ap("public/acYlc/acYlc")
    self.layerNum = layerNum
    self.taskData = taskData
    local taskType
    local vo = acYlcVoApi:getAcVo()
    local cfg = acYlcVoApi:getCfg()

    if onlyAttack then
        self.taskCfg = cfg.taskList[onlyAttack]
        taskType = self.taskCfg.type1
    else
        self.taskCfg = cfg.taskList[taskData[2][2]]
        taskType = taskData[2][1]
    end

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("acYlc_pb"..(self.taskCfg.quality)..".png", CCRect(460, 50, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    G_addSp(self.bgLayer, ccp(70,self.thisH-60), "acYlc_taskPic_t"..taskType..".png", {anchorCcp=ccp(0.5,0.5), childNum=0})
    
    local titleLb = GetTTFLabel(getlocal("acYlc_taskTitle"..taskType), G_getLS(24,18))
    titleLb:setAnchorPoint(ccp(0, 0.5))
    titleLb:setPosition(220, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local colorTb = {G_ColorGreenLine,G_ColorBlue,G_ColorPurple}
    local tempLb1 = G_addLb(self.bgLayer, ccp(190, self.thisH-70), getlocal("acYlc_lb1"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    G_addLb(tempLb1, ccp(G_getW(tempLb1) + 5, G_getH(tempLb1)/2), getlocal("acYlc_qName"..self.taskCfg.quality), G_getLS(20,16), {anchorCcp=ccp(0,0.5),fColor=colorTb[self.taskCfg.quality]})
    if taskType == 1 then--任务
        local taskStr = G_getTaskName(self.taskCfg.type2,{FormatNumber(taskData[1]),FormatNumber(self.taskCfg.value)})
        G_addWrapLb(self.bgLayer, ccp(190, self.thisH-97), getlocal("acYlc_qLb1",{taskStr}), G_getLS(20,16), 250, {anchorCcp=ccp(0, 1), lbType="left", lbTypeV="top"})
    elseif taskType == 2 then--打怪
        -- local targetPos = island and {island.x,island.y} or taskData[2][3]
        -- local moveTime=GetTimeStr(((MarchTimeConsume({playerVoApi:getMapX(),playerVoApi:getMapY()},targetPos)/cfg.speed[1] + cfg.speed[2])))
        -- G_addLb(self.bgLayer, ccp(190, self.thisH-97), getlocal("acYlc_qLb3",{moveTime}), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    elseif taskType == 3 then--探索
        -- local targetPos = island and {island.x,island.y} or taskData[2][3]
        -- local moveTime=GetTimeStr(((MarchTimeConsume({playerVoApi:getMapX(),playerVoApi:getMapY()},targetPos)/cfg.speed[1] + cfg.speed[2])))
        -- G_addLb(self.bgLayer, ccp(190, self.thisH-97), getlocal("acYlc_qLb3",{moveTime}), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    end

    G_addScale9Sp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-190), "infoStation_bkg5.png", CCRect(12, 12, 1, 1), CCSizeMake(self.thisW-10, 28), {anchorCcp=ccp(0.5,0.5)} )  
    G_addLb(self.bgLayer, ccp(self.thisW*0.5, self.thisH-190), getlocal("infoStation_mInfo_knhd"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    local reward = FormatItem(self.taskCfg.r)
    for k, v in pairs(reward) do
        v.showSMark1 = getlocal("ac_qhpd_lb1")
    end
    if self.taskCfg.poolReward then
        for k, v in pairs(self.taskCfg.poolReward) do
            if cfg[v] then
                for kk, vv in pairs(FormatItem(cfg[v])) do
                    table.insert(reward,vv)
                end
            end
        end
    end
    G_addRewardListTableView(self.bgLayer,CCSizeMake(self.thisW-20,123),ccp(10,60),self.layerNum,reward,{isShowFDJ=true,isShowNum=true,cellWidth=80,itemSpace=10})

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setScale(1.1)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-G_getW(closeBtnItem)-22,self.thisH-G_getH(closeBtnItem)-10))
    self.bgLayer:addChild(self.closeBtn)

    --刷新按钮
    local function refreshFunc()
        local costNum = cfg.onerefreshcost[vo.retask[1]+1] or cfg.onerefreshcost[#cfg.onerefreshcost]
        if vo.retask[2] and G_isToday(vo.retask[2]) == false then
            costNum = cfg.onerefreshcost[1]
        end
        local function sureCallBack()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.ylc then
                    -- worldBaseVoApi:clear()
                    -- worldScene:dispose()
                    worldScene:refreshShow()
                    playerVoApi:setGems(playerVoApi:getGems() - costNum)
                    acYlcVoApi:updateData(sData.data.ylc)
                    eventDispatcher:dispatchEvent("acYlc.refresh",{})
                    local taskTb = acYlcVoApi:getTaskTb()
                    for k, v in pairs(taskTb) do
                        if v[2][5] == self.taskData[2][5] then
                            require "luascript/script/game/scene/gamedialog/activityAndNote/acYlcTaskSD"
                            local sd=acYlcTaskSD:new()
                            sd:init(self.layerNum+1, v)
                        end
                    end
                end
                self:close()
            end
            socketHelper:acYlc_retask(self.taskData[2][5],realSwitchSubTab)
        end
        local function rechargeSureCallBack()
            --去充值界面
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            G_closeAllCommonDialog()
            local laylerNum = self.layerNum+1
            vipVoApi:showRechargeDialog(laylerNum)    
        end
        if playerVo.gems >= costNum then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("acYlc_lb9",{costNum}),nil,self.layerNum+1)
        elseif playerVo.gems < costNum then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24",{costNum}),nil,self.layerNum+1)
        end
    end

    if onlyAttack then
        
    else
        local refreshBtnItem = GetButtonItem("acYlc_refreshBtn.png","acYlc_refreshBtn.png","acYlc_refreshBtn.png",refreshFunc,nil,nil,nil);
        refreshBtnItem:setPosition(ccp(0,0))
        refreshBtnItem:setAnchorPoint(CCPointMake(0,0))
        refreshBtnItem:setScale(0.8)
        self.refreshBtn = CCMenu:createWithItem(refreshBtnItem)
        self.refreshBtn:setTouchPriority(-(layerNum-1)*20-4)
        self.refreshBtn:setPosition(ccp(350, 20))
        self.bgLayer:addChild(self.refreshBtn)
    end
    
    local function gotoFun()
        self:close()
        G_closeAllCommonDialog()
        if taskType == 1 then
            G_goToDialog(self.taskCfg.type2, self.layerNum+1, nil)
        else
            if mainUI:changeToWorld()==true then
                local posTb=taskData[2][3]
                worldScene:focus(posTb[1], posTb[2])
                local function callFun()
                    worldScene:setInfoStationGoFightFun(nil)
                    local baseVo = worldBaseVoApi:getBaseVo(posTb[1], posTb[2])
                    if baseVo and (baseVo.type==G_landType_acYlc_t1 or baseVo.type==G_landType_acYlc_t2 or baseVo.type==G_landType_acYlc_t3) then
                        worldScene:clickIslandHandler(baseVo)
                    end
                end
                local baseVo = worldBaseVoApi:getBaseVo(posTb[1], posTb[2])
                if baseVo and (baseVo.type==G_landType_acYlc_t1 or baseVo.type==G_landType_acYlc_t2 or baseVo.type==G_landType_acYlc_t3) then
                    worldScene:clickIslandHandler(baseVo)
                else
                    worldScene:setInfoStationGoFightFun(callFun)
                end
                
            end
        end
    end
    local function getReward()
        local function realSwitchSubTab1(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.ylc then
                acYlcVoApi:updateData(sData.data.ylc)
                if sData.data.reward then
                    FormatItem2(sData.data.reward, true, true)
                end
                self:close()
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper:acYlc_getrwd(self.taskData[2][5],realSwitchSubTab1)
    end
    local btnStr = getlocal("activity_heartOfIron_goto")
    local btnFunc = gotoFun
    local enabled = true
    local btnPic = "newUI_btn1.png"

    if onlyAttack then
        btnPic = "newUI_btn2.png"
        taskType = self.taskCfg.type1
        if taskType == 2 then
            btnStr = getlocal("RankScene_attack")
        elseif taskType == 3 then
            btnStr = getlocal("activity_equipSearch_subTitle_1")
        end
        local function attFunc()
            self:close()

            require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
            local td = tankAttackDialog:new(island.type, island, 4)
            local tbArr = {getlocal("AEFFighting"), getlocal("dispatchCard"), getlocal("repair")}
            local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("AEFFighting"), true, 7)
            sceneGame:addChild(dialog, 4)
        end
        btnFunc = attFunc
    else
        if taskData[3] ~= 0 then
            btnStr = getlocal("activity_wanshengjiedazuozhan_complete")
            enabled = false
        elseif taskData[1] >= (type(self.taskCfg.value) == "number" and self.taskCfg.value or 1) then
            btnStr = getlocal("daily_scene_get")
            btnPic = "newUI_btn2.png"
            btnFunc = getReward
        end
    end

    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, 15), btnStr, btnPic,btnPic, btnFunc, {enabled=enabled,anchorCcp=ccp(0.5,0)})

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