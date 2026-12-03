--战术组件协助探宝小面板
tacLotteryHelpSDialog=smallDialog:new()

function tacLotteryHelpSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogWidth=600
    nc.dialogHeight=700
    nc.contentLayer = nil--内容
    nc.lotteryInfo = nil--探宝信息
    nc.parentDialog = nil--列表界面，有些情况下需要刷新数据
    nc.space = 80--行间高度
    return nc
end

function tacLotteryHelpSDialog:init(lotteryInfo,parentDialog,layerNum)
    self.isTouch=nil
    self.layerNum=layerNum
    self.lotteryInfo = lotteryInfo
    self.parentDialog = parentDialog
    local function nilFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local userName = ""
    if self.lotteryInfo then
        userName = self.lotteryInfo.name
    end
    local titleLb=GetTTFLabel(getlocal("tacLottery_forSb",{userName}),G_t4)
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight - 23))
    dialogBg:addChild(titleLb,1)

    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(closeBtn)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)

    if self.lotteryInfo then
        --任务品质
        local taskQuality = self.lotteryInfo:getTaskQuality()
        local qualityColor = tacticalVoApi:getTaskQualityColor(taskQuality)
        local effectIndex = 1
        self.bgSp = CCSprite:create("public/tactical/tacLottery_effect"..effectIndex..".jpg")
        self.bgSp:setAnchorPoint(ccp(0.5,1))
        self.bgSp:setPosition(ccp(self.dialogWidth*0.5,self.dialogHeight - 50))
        self.bgSp:setScale((self.dialogWidth-4)/self.bgSp:getContentSize().width)
        dialogBg:addChild(self.bgSp,2)


        local taskNameLb = GetTTFLabel(getlocal("tacLottery_taskName",{getlocal("tacLottery_quality"..taskQuality)}),G_t5)
        local lbBg =LuaCCScale9Sprite:createWithSpriteFrameName("tacLottery_titleBg_"..taskQuality..".png",CCRect(59, 14, 2, 2),function()end)
        lbBg:setContentSize(CCSizeMake(taskNameLb:getContentSize().width+20,taskNameLb:getContentSize().height+6))
        lbBg:setAnchorPoint(ccp(0.5,1))
        lbBg:setPosition(ccp(self.dialogWidth*0.5,self.dialogHeight - 60))
        dialogBg:addChild(lbBg,3)

        lbBg:addChild(taskNameLb)
        taskNameLb:setAnchorPoint(ccp(0.5,0.5))
        taskNameLb:setPosition(ccp(lbBg:getContentSize().width * 0.5, lbBg:getContentSize().height * 0.5))
        taskNameLb:setColor(qualityColor)

        local posY = self.bgSp:getPositionY() - self.bgSp:getContentSize().height * self.bgSp:getScale() + self.space * 0.5

        local btId = self.lotteryInfo:getShipId()--探宝者派出的部队
        if btId then
            btId = tonumber(RemoveFirstChar(btId))
            local teamLb = GetTTFLabelWrap(getlocal("allianceDomain_scout_troop_info")..":",G_t5,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            teamLb:setAnchorPoint(ccp(0,0.5))
            teamLb:setPosition(ccp(40,posY))
            dialogBg:addChild(teamLb,4)

            local teamLb2 = GetTTFLabel(getlocal(tankCfg[btId].name),G_t4)
            teamLb2:setAnchorPoint(ccp(0,0.5))
            teamLb2:setPosition(ccp(teamLb:getPositionX() + teamLb:getContentSize().width + 5,posY))
            dialogBg:addChild(teamLb2,4)

            local teamLb3 = GetTTFLabel(tostring(self.lotteryInfo:getShipNum()),G_t5)
            teamLb3:setAnchorPoint(ccp(0,0.5))
            teamLb3:setPosition(ccp(teamLb2:getPositionX() + teamLb2:getContentSize().width + 5,posY))
            dialogBg:addChild(teamLb3,4)
        end
        posY = posY - self.space

        local recommendTroopBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
        recommendTroopBg:setAnchorPoint(ccp(0.5,0.5))
        recommendTroopBg:setPosition(self.dialogWidth*0.5,posY)
        dialogBg:addChild(recommendTroopBg,5)

        local recommendTroopLb=GetTTFLabelWrap(getlocal("tacLottery_recommend_troop"),G_t5,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        recommendTroopLb:setAnchorPoint(ccp(0,0.5))
        recommendTroopLb:setPosition(40,posY)
        dialogBg:addChild(recommendTroopLb,6)

        local perfectStr = tacticalVoApi:getPerfectShipStr(self.lotteryInfo:getPerfectId())
        local recommendTroopLb2=GetTTFLabel(perfectStr,G_t4)
        if recommendTroopLb2:getContentSize().width > 300 then
            recommendTroopLb2 = GetTTFLabelWrap(perfectStr,G_t4,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        end
        recommendTroopLb2:setAnchorPoint(ccp(0,0.5))
        recommendTroopLb2:setPosition(recommendTroopLb:getPositionX()+recommendTroopLb:getContentSize().width+5,posY)
        dialogBg:addChild(recommendTroopLb2,6)

        local recommendTroopLb3=GetTTFLabel(tostring(self.lotteryInfo:getShipNum()),G_t4)
        recommendTroopLb3:setAnchorPoint(ccp(0,0.5))
        recommendTroopLb3:setPosition(recommendTroopLb2:getPositionX()+recommendTroopLb2:getContentSize().width+5,posY)
        dialogBg:addChild(recommendTroopLb3,6)
    end

    self:update()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function tacLotteryHelpSDialog:update()
    if self.contentLayer then
        self.contentLayer:removeFromParentAndCleanup(true)
        self.contentLayer = nil
    end
    self.contentLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentLayer:setContentSize(CCSizeMake(self.dialogWidth-4,self.bgSp:getPositionY()- self.bgSp:getContentSize().height * self.bgSp:getScale()-100))
    self.bgLayer:addChild(self.contentLayer,1)
    self.contentLayer:setAnchorPoint(ccp(0,0))
    self.contentLayer:setPosition(ccp(2,100))
    if self.lotteryInfo then
        local uId = playerVoApi:getUid() 
        if self.lotteryInfo.uid ~= uId then--不是当前玩家的探宝
            if self.lotteryInfo:checkIfHelped() == true then
                self:showInHelp()
            else
                self:showNoHelp()
            end
        end
    end
end

--显示正在帮助探宝的界面
function tacLotteryHelpSDialog:showInHelp()
    local layerW = self.contentLayer:getContentSize().width
    local layerH = self.contentLayer:getContentSize().height
    local max = tacticalVoApi:getHelpPlaceCfg()
    local posY = layerH - self.space * 1.5
    for i=1,max do
        local helpBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
        helpBg:setAnchorPoint(ccp(0.5,0.5))
        helpBg:setPosition(layerW*0.5,posY)
        self.contentLayer:addChild(helpBg)

        local helpLb = GetTTFLabelWrap(getlocal("tacLottery_team",{i})..":",G_t5,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        helpLb:setAnchorPoint(ccp(0,0.5))
        helpLb:setPosition(ccp(40,posY))
        self.contentLayer:addChild(helpLb)

        local helpInfo = self.lotteryInfo.helper[i]
        local helpStr = ""
        local fontSize
        if helpInfo then--{uid,name,pic,tid,tnum}
            local helpName = helpInfo[2] or ""
            local tId = tonumber(helpInfo[4]) or tonumber(RemoveFirstChar(helpInfo[4]))
            helpStr = getlocal("championshipWar_memberTroop",{helpName})
            fontSize = G_t5
            local teamLb = GetTTFLabel(getlocal(tankCfg[tId].name),G_t4)
            if teamLb:getContentSize().width > 300 then
                teamLb = GetTTFLabelWrap(getlocal(tankCfg[tId].name),G_t4,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            end
            teamLb:setAnchorPoint(ccp(0,0.5))
            teamLb:setPosition(ccp(helpLb:getPositionX() + helpLb:getContentSize().width+5,posY- self.space*0.5 ))
            self.contentLayer:addChild(teamLb)

            local numLb = GetTTFLabel(tostring(helpInfo[5]),G_t5)
            numLb:setAnchorPoint(ccp(0,0.5))
            numLb:setPosition(ccp(teamLb:getPositionX() + teamLb:getContentSize().width+5,teamLb:getPositionY()))
            self.contentLayer:addChild(numLb)
        else
            helpStr = getlocal("email_zanwu")
            fontSize = G_t6
        end

        local helpLb2 = GetTTFLabelWrap(helpStr,fontSize,CCSizeMake(layerW-helpLb:getPositionX()-helpLb:getContentSize().width-45,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        helpLb2:setAnchorPoint(ccp(0,0.5))
        helpLb2:setPosition(ccp(helpLb:getPositionX() + helpLb:getContentSize().width+5,posY))
        self.contentLayer:addChild(helpLb2)
        
        posY = posY - self.space
    end

    posY = - 50
    
    local function overSuccessFun(returnFlag)
        if returnFlag == nil then
            do return end
        end
        
        if returnFlag == 0 then--终止协助成功
            self.lotteryInfo:removeHelper(playerVoApi:getUid())
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_overSuccess"),30)
            self:update()
        -- elseif returnFlag == 1 then--探宝已结束
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_overFail_1"),30)
        -- elseif returnFlag == 2 then--探宝已被终止如：探宝者已不在该军团
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_overFail_2"),30)
        -- elseif returnFlag == 3 then--协助探宝被强制终止，如被踢
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_overFail_3"),30)
        end
        if self.parentDialog then
            self.parentDialog:updateData()
        end
        if returnFlag ~= 0 then
            self:close()
        end
    end
    --撤回部队
    local function overFun()
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if selfAlliance~=nil then
            local function sureFunc()
                tacticalVoApi:endHelpLottery(self.lotteryInfo:getTaskId(),overSuccessFun)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFunc,getlocal("dialog_title_prompt"),getlocal("tacLottery_overHelpTip"),nil,self.layerNum+1)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_helpFail_4"),30)
            self:close()
        end
    end
    
    local overItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",overFun,nil,getlocal("tacLottery_overHelp"),G_t8)
    overItem:setAnchorPoint(ccp(0.5,0.5))
    local overBtn=CCMenu:createWithItem(overItem)
    overBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    overBtn:setPosition(ccp(layerW * 0.5,posY))
    self.contentLayer:addChild(overBtn)
end

--显示没有帮助探宝的界面
function tacLotteryHelpSDialog:showNoHelp()
    local layerW = self.contentLayer:getContentSize().width
    local layerH = self.contentLayer:getContentSize().height

    local posY = layerH - self.space * 1.5
    local selectedBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
    selectedBg:setAnchorPoint(ccp(0.5,0.5))
    selectedBg:setPosition(layerW*0.5,posY)
    self.contentLayer:addChild(selectedBg)

    local selectedTLb = GetTTFLabelWrap(getlocal("tacLottery_selected_troop"),G_t5,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    selectedTLb:setAnchorPoint(ccp(0,0.5))
    selectedTLb:setPosition(40,posY)
    self.contentLayer:addChild(selectedTLb)

    local selectedLb = GetTTFLabel(getlocal("email_zanwu"),G_t6,true)
    selectedLb:setAnchorPoint(ccp(0,0.5))
    selectedLb:setPosition(selectedTLb:getPositionX() + selectedTLb:getContentSize().width + 5,posY)
    self.contentLayer:addChild(selectedLb)

    local selectedLb2 = GetTTFLabel("",G_t5)
    selectedLb2:setAnchorPoint(ccp(0,0.5))
    selectedLb2:setPosition(selectedLb:getPositionX() + selectedLb:getContentSize().width + 5,posY)
    self.contentLayer:addChild(selectedLb2)


    --协助队列
    posY = posY - self.space
    local cur = self.lotteryInfo:getHelperNum()
    local max = tacticalVoApi:getHelpPlaceCfg()
    local helpLb=GetTTFLabelWrap(getlocal("tacLottery_myHelpTeamNum"),G_t5,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    helpLb:setAnchorPoint(ccp(0,0.5))
    helpLb:setPosition(40,posY)
    self.contentLayer:addChild(helpLb)

    local helpLb2=GetTTFLabel(cur.."/"..max,G_t5)
    helpLb2:setAnchorPoint(ccp(0,0.5))
    helpLb2:setPosition(helpLb:getPositionX() + helpLb:getContentSize().width+5,posY)
    self.contentLayer:addChild(helpLb2)

    posY = posY - self.space * 0.5

    local selectedTid--选择的协助探宝的船id

    local function selectFun()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function selectCallBack(id)
            selectedTid = id
            local str,str2 = getlocal("email_zanwu"),""
            if selectedTid and tankCfg[selectedTid] then
                str = getlocal(tankCfg[selectedTid].name)
                str2 = tostring(self.lotteryInfo:getShipNumForHelp())
            end
            selectedLb:setString(str)
            local colcfg=colorCfg[str]
            if colcfg~=nil then
                selectedLb:setColor(colcfg)
            end
            selectedLb2:setString(str2)
            selectedLb2:setPositionX(selectedLb:getPositionX() + selectedLb:getContentSize().width + 5)
        end
        tacticalVoApi:showSelectFleetSmallDialog(selectedTid,self.lotteryInfo:getShipNumForHelp(),self.layerNum+1,selectCallBack)
    end
    
    local selectItem=GetButtonItem("tacLottery_btn1.png","tacLottery_btn1.png","tacLottery_btn1.png",selectFun,nil,getlocal("tacLottery_select_troop"),G_t10)
    local selectBtn=CCMenu:createWithItem(selectItem)
    selectBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    selectBtn:setPosition(ccp(layerW*0.5,posY))
    self.contentLayer:addChild(selectBtn)


    posY = - 50
    local function helpSuccess(returnFlag)
        if returnFlag == nil then
            do return end
        end
        if returnFlag == 0 then--协助成功
            self.lotteryInfo:addHelper(playerVoApi:getUid(),playerVoApi:getPlayerName(),playerVoApi:getPic(),"a"..selectedTid,self.lotteryInfo:getShipNumForHelp())--uid,name,pic,tid,tnum
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_helpSuccess"),30)
            self:update()
        -- elseif returnFlag == 1 then--探宝已结束
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_helpFail_1"),30)
        -- elseif returnFlag == 2 then--协助队列已满
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_helpFail_2"),30)
        -- elseif returnFlag == 3 then--探宝者已不在该军团
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_helpFail_3"),30)
        -- elseif returnFlag == 4 then--当前玩家已不在该军团，如被踢
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_helpFail_4"),30)
        end
        if self.parentDialog then
            self.parentDialog:updateData()
        end
        if returnFlag ~= 0 then
            self:close()
        end
    end

    --协助探宝
    local function helpFun()
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if selfAlliance~=nil then
            if tacticalVoApi:getHelpLotteryTbSize() >= tacticalVoApi:getHelpTeamNumOneTime() then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_helpFail_5"),30)
                do return end
            end

            if selectedTid then
                tacticalVoApi:helpLottery(self.lotteryInfo:getTaskId(),selectedTid,helpSuccess)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_gotoFail_2"),30)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_helpFail_4"),30)
            self:close()
        end
    end

    --一键派遣
    local function oneKeyFun()
        local function onConfirm()
            selectedTid = tacticalVoApi:getBestShipForLottery(nil,self.lotteryInfo:getShipNumForHelp())
            helpFun()
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("tacLottery_oneKeyTip"),nil,self.layerNum+1)
    end
    
    local oneKeyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",oneKeyFun,nil,getlocal("tacLottery_oneKey"),G_t8)
    oneKeyItem:setAnchorPoint(ccp(0.5,0.5))
    local oneKeyBtn=CCMenu:createWithItem(oneKeyItem)
    oneKeyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    oneKeyBtn:setPosition(ccp(layerW * 0.5 - 120,posY))
    self.contentLayer:addChild(oneKeyBtn)
    
    --协助
    local gotoItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",helpFun,nil,getlocal("tacLottery_helpBtn"),G_t8)
    gotoItem:setAnchorPoint(ccp(0.5,0.5))
    local gotoBtn=CCMenu:createWithItem(gotoItem)
    gotoBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    gotoBtn:setPosition(ccp(layerW * 0.5 + 120,posY))
    self.contentLayer:addChild(gotoBtn)
    if cur >= max then
        oneKeyItem:setEnabled(false)
        gotoItem:setEnabled(false)
    end
end

function tacLotteryHelpSDialog:dispose()
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.contentLayer = nil--内容
    self.isTouch=nil
    self.layerNum=nil
    self.lotteryInfo = nil--探宝信息
    self.parentDialog = nil--列表界面，有些情况下需要刷新数据
    self.space = nil--行间高度
    self = nil
end
