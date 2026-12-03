acYlcBossSD = smallDialog:new()
function acYlcBossSD:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 640
    nc.thisH = 668

    return nc
end


function acYlcBossSD:dispose()
    G_rp("public/infoStation")
    G_rp("public/acYlc/acYlc")
    self.thisW = nil
    self.thisH = nil
end

function acYlcBossSD:init(layerNum,taskData,onlyAttack,island,callBack)
    G_ap("public/infoStation")
    G_ap("public/acYlc/acYlc")
    self.layerNum = layerNum
    self.taskData = taskData
    self.island = island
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
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("acYlc_bossBg1.png", CCRect(460, 50, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    G_addScale9Sp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-410), "acYlc_bossBg2.png", CCRect(12, 12, 1, 1), CCSizeMake(526,32), {anchorCcp=ccp(0.5,0.5)} )  
    G_addLb(self.bgLayer, ccp(self.thisW*0.5, self.thisH-410), getlocal("infoStation_mInfo_knhd"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    -- local targetPos = island and {island.x,island.y} or taskData[2][3][1]
    -- local moveTime=GetTimeStr(((MarchTimeConsume({playerVoApi:getMapX(),playerVoApi:getMapY()},targetPos)/cfg.speed[1] + cfg.speed[2])))
    -- G_addLb(self.bgLayer, ccp(self.thisW/2+250, self.thisH-370), getlocal("acYlc_qLb3",{moveTime}), G_getLS(20,16), {anchorCcp=ccp(1,0.5)})

    local reward = FormatItem(self.taskCfg.r,nil,true)
    for k, v in pairs(reward) do
        v.showSMark1 = getlocal("ac_qhpd_lb1")
    end
    if self.taskCfg.poolReward then
        for k, v in pairs(self.taskCfg.poolReward) do
            if cfg[v] then
                for kk, vv in pairs(FormatItem(cfg[v],nil,true)) do
                    table.insert(reward,vv)
                end
            end
        end
    end
    G_addRewardListTableView(self.bgLayer,CCSizeMake(self.thisW-130,170),ccp(65,110),self.layerNum,reward,{isShowFDJ=true,isShowNum=true,cellWidth=80,itemSpace=10})

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setScale(1.1)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-G_getW(closeBtnItem)-60,self.thisH-G_getH(closeBtnItem)-40))
    self.bgLayer:addChild(self.closeBtn)

    local btnStr = getlocal("activity_heartOfIron_goto")
    local btnFunc = function()
        if mainUI:changeToWorld()==true then
            local posTb=taskData[2][3][1]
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
        self:close()
        G_closeAllCommonDialog()
    end
    local enabled = true
    local btnPic = "newUI_btn1.png"

    if onlyAttack then
        local function solo()
            self:close()
            require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
            local td = tankAttackDialog:new(island.type, island, 4)
            local tbArr = {getlocal("AEFFighting"), getlocal("dispatchCard"), getlocal("repair")}
            local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("AEFFighting"), true, 7)
            sceneGame:addChild(dialog, 4)
        end
        local function gather()
            if armyGatherVoApi:checkCanCreateOrJoinGather(true,noPrompt,onlyAttack) == false then
                return
            end
            if playerVoApi:getPlayerAid()==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_unitepower_tab1_lb5"),30)
                return
            end
            local function showCallBack()
                self:close()
            end
            if armyGatherVoApi:checkCanGather(self.island.type) == true then
                armyGatherVoApi:showAttackEditTroopsDialog(self.layerNum+1,self.island,true,showCallBack)
            end
        end

        G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5-140, 50), getlocal("acYlc_lb7"), "newUI_btn1.png","newUI_btn1.png", solo, {enabled=enabled,anchorCcp=ccp(0.5,0)})
        local temp,gBnt1 = G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5+140, 50), getlocal("acYlc_lb8"), "newUI_btn2.png","newUI_btn2.png", gather, {enabled=enabled,anchorCcp=ccp(0.5,0)})
        local gLb1 = G_addLb(self.bgLayer, ccp(gBnt1:getPositionX()-15, gBnt1:getPositionY()+73), getlocal("acYlc_lb11",{cfg.extraNums[1],cfg.extraNums[2]}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
        G_addSp(gLb1, ccp(G_getW(gLb1)-5,G_getH(gLb1)/2), FormatItem(cfg.shopProp)[1].pic, {anchorCcp=ccp(0,0.5), childNum=0,scale=0.4})

    else
        if taskData[3] ~= 0 then
            btnStr = getlocal("activity_wanshengjiedazuozhan_complete")
            enabled = false
            G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, 50), btnStr, btnPic,btnPic, btnFunc, {enabled=enabled,anchorCcp=ccp(0.5,0)})
        elseif taskData[1] >= (type(self.taskCfg.value) == "number" and self.taskCfg.value or 1) then
            btnStr = getlocal("daily_scene_get")
            btnPic = "newUI_btn2.png"
            btnFunc = function()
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
            G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, 50), btnStr, btnPic,btnPic, btnFunc, {enabled=enabled,anchorCcp=ccp(0.5,0)})
        else
            G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, 50), btnStr, btnPic,btnPic, btnFunc, {enabled=enabled,anchorCcp=ccp(0.5,0)})
        end
    end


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