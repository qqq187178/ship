playerTroopsUseDialog=smallDialog:new()

function playerTroopsUseDialog:new(nameLb,soldiersLbNum2)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.nameLb=nameLb
    self.soldiersLbNum2=soldiersLbNum2
    return nc
end

function playerTroopsUseDialog:init(isTouch,isuseami,layerNum,bgSrc,dialogSize,bgRect)
    self.layerNum=layerNum
    self.isTouch=istouch
    self.isUseAmi=isuseami
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,bgRect,function()end)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=dialogSize
    self.bgLayer:setContentSize(self.bgSize)
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(dialogSize.width-closeBtnItem:getContentSize().width-8,dialogSize.height-closeBtnItem:getContentSize().height-8))
    dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("player_troop_tip_title"),22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(dialogSize.width*0.5,dialogSize.height-titleLb:getContentSize().height/2-10))
    dialogBg:addChild(titleLb)

    local blackBg=G_addScale9Sp(dialogBg, ccp(dialogSize.width*0.5,dialogSize.height-50), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(dialogSize.width-2,100), {anchorCcp=ccp(0.5, 1), chilNum=1, opacity=0} )

    local descLab=GetTTFLabelWrap(getlocal("player_troop_tip_desc"),20,CCSizeMake(G_getW(blackBg)-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLab:setAnchorPoint(ccp(0,0.5))
    descLab:setPosition(ccp(10,G_getH(blackBg)*0.5))
    blackBg:addChild(descLab,1)

    local blackBg=G_addScale9Sp(dialogBg, ccp(dialogSize.width*0.5,100), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(dialogSize.width-16,150), {anchorCcp=ccp(0.5, 0), chilNum=1} )
    local itemData = {p={}}
    itemData.p["p20"] = 0
    local item = FormatItem(itemData)[1]
    G_dayin(item)
    G_addItem(dialogBg, layerNum, ccp(dialogSize.width*0.5, 145), 80, item, {anchorCcp=ccp(0.5,0), touchNum=5})
    local hasNum=bagVoApi:getItemNumId(item.id)
    self.ownLb = G_addLb(dialogBg, ccp(dialogSize.width*0.5, 135), getlocal("ownedPropNum",{hasNum}), 20, {anchorCcp=ccp(0.5,1)})

    local function buyTen()
        PlayEffect(audioCfg.mouseClick)
        self:goTroops(10)
    end
    local tenItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",buyTen,2,getlocal("player_troop_tip_btn2"),22)
    local tenMenu=CCMenu:createWithItem(tenItem);
    tenMenu:setPosition(ccp(dialogSize.width*0.75,50))
    tenMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(tenMenu)
    
    local function buyOne()
         PlayEffect(audioCfg.mouseClick)
         self:goTroops(1)
    end
    local oneItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",buyOne,2,getlocal("player_troop_tip_btn1"),22)
    local oneMenu=CCMenu:createWithItem(oneItem);
    oneMenu:setPosition(ccp(dialogSize.width*0.25,50))
    oneMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(oneMenu)

    self:show()


    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function playerTroopsUseDialog:checkForTaskGuide()
    local haveNum=bagVoApi:getItemNumId(20)--拥有统率书数量
    local playerTroops=playerVoApi:getTroops()--统率等级
    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if state and state ~= "false" and taskCfg.type == "jq10" and (haveNum == 0 or playerTroops >= taskCfg.num[1]) then
        chapterTaskVoApi:stopCurStep()
    end
end

function playerTroopsUseDialog:checkTroops(num)
    local troopsLevel=playerVoApi:getTroops()
    local playerLevel=playerVoApi:getPlayerLevel()
    --如果功勋等级达到玩家等级，关闭升级面板
    if troopsLevel>=playerLevel then
        chapterTaskVoApi:stopCurStep()
        self:close()
    end
end

function playerTroopsUseDialog:updataTroops(num)
    --统计使用物品
    statisticsHelper:useItem("p20",num)
    --玩家信息面板tick中会自动刷新，所以这里不需要刷新了
    -- self.nameLb:setString(getlocal("leaderLevel",{playerVoApi:getTroops()}))
    -- self.soldiersLbNum2:setString(playerVoApi:getTroopsNum())
    if chapterTaskVoApi then
        chapterTaskVoApi:addTaskProgressByType("jq10")
    end
    self:checkTroops()
end

function playerTroopsUseDialog:goTroops(num)
    local function serverTroopsUp_one(fn,data)
        local cresult,retTb=base:checkServerData(data)
        if cresult==true then
            if retTb.data.status==1 then
                
                local playerTroops=playerVoApi:getTroops()
                if playerTroops>=50 and (playerTroops%5)==0 then
                    local message={key="chatSystemMessage1",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),playerTroops}}
                    chatVoApi:sendSystemMessage(message)
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("player_info_leader_prompt_success",{playerVoApi:getTroopsNum()}),28)
                mainUI:commandedLevelUpgrade()
                self:checkForTaskGuide()

                self:updataTroops(1)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("player_info_leader_prompt_fail"),28)
            end
            local itemData = {p={}}
            itemData.p["p20"] = 0
            local item = FormatItem(itemData)[1]
            local hasNum=bagVoApi:getItemNumId(item.id)
            self.ownLb:setString(getlocal("ownedPropNum",{hasNum}))
        end
    end

    local function serverTroopsUp_ten(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local stateTb=sData.data.result
            require "luascript/script/game/scene/gamedialog/playerDialog/playerTroopsTenDialog"
            local sd=playerTroopsTenDialog:new()
            local function callFun()
                self:updataTroops(10)
            end
            sd:init(true,true,self.layerNum+1,"newUI_bkg2.png",CCSizeMake(540,650),CCRect(268, 50, 1, 1),callFun,stateTb)
            local itemData = {p={}}
            itemData.p["p20"] = 0
            local item = FormatItem(itemData)[1]
            local hasNum=bagVoApi:getItemNumId(item.id)
            self.ownLb:setString(getlocal("ownedPropNum",{hasNum}))
        end
    end

    local haveNum=bagVoApi:getItemNumId(20)--拥有的数量
    local buyNum=num-haveNum--需要购买的数量
    local oneCost=tonumber(propCfg["p20"].gemCost)--单本消耗钻石
    local needBuyCost=oneCost*buyNum--缺书的购买金额

    local function troopsCallFun()
        --统计使用物品
        statisticsHelper:useItem("p20",num)
        if num==1 then
            socketHelper:troopsUp(serverTroopsUp_one)
        else
            socketHelper:user_multitroopsup(serverTroopsUp_ten)
            -- serverTroopsUp_ten()
        end
    end

    local function buyProp()
        local function callbackBuyprop(fn,data)
            if base:checkServerData(data)==true then
                --统计购买物品
                statisticsHelper:buyItem("p20",oneCost,buyNum,needBuyCost)
                local name=FormatItem({p={p20=1}})[1].name
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{name}),28)
                troopsCallFun()
            end
        end
        socketHelper:buyProc("20",callbackBuyprop,buyNum)
    end

    if buyNum>0 then
        if playerVoApi:getGems()>=needBuyCost then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyProp,getlocal("dialog_title_prompt"),getlocal("player_troop_buy_tips",{num,needBuyCost}),nil,self.layerNum+1)
        else
            local function buyGems()
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{needBuyCost,playerVoApi:getGems(),needBuyCost-playerVoApi:getGems()}),nil,self.layerNum+1)
        end
    else
        troopsCallFun()
    end
end

function playerTroopsUseDialog:dispose()
end
