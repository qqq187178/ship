--战术组件探宝信息小面板
tacLotterySDialog=smallDialog:new()

function tacLotterySDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogWidth=600
    nc.dialogHeight=700
    nc.parentDialog = nil
    nc.timeCDBg = nil--CD
    nc.contentLayer = nil--内容
    nc.effectIndex = nil
    nc.inLotteryPath=nil
    nc.noLotteryPath=nil
    return nc
end

function tacLotterySDialog:init(layerNum,parentDialog,showLotteryInfo)
    base:addNeedRefresh(self)

    self.isTouch=nil
    self.layerNum=layerNum
    self.parentDialog = parentDialog
    self.showLotteryInfo = showLotteryInfo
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
    
    local titleLb=GetTTFLabel(getlocal("tacLottery_goto"),G_t4)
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

    self:update()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function tacLotterySDialog:update()
    self.timeCDBg = nil
    if self.contentLayer then
        self.contentLayer:removeFromParentAndCleanup(true)
        self.contentLayer = nil
    end
    self.contentLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentLayer:setContentSize(CCSizeMake(self.dialogWidth-4,self.dialogHeight-150))
    self.contentLayer:setAnchorPoint(ccp(0,0))
    self.contentLayer:setPosition(ccp(2,100))
    self.bgLayer:addChild(self.contentLayer)
    if self:showInLottery() == false and self.showLotteryInfo == nil then
        if tacticalVoApi:getCanLotteryTimesToday() > 0 then
            self:showNoLottery()
        else
            self:close()
        end
    end
end

--显示正在探宝中的界面
function tacLotterySDialog:showInLottery()
    local info
    if self.showLotteryInfo then
        info = self.showLotteryInfo
    else
        info = tacticalVoApi:getLotteryInfo()
    end
    if info == nil then
        do return false end
    end
    --任务品质
    local taskQuality = info:getTaskQuality()
    local qualityColor = tacticalVoApi:getTaskQualityColor(taskQuality)

    local layerW = self.contentLayer:getContentSize().width
    local layerH = self.contentLayer:getContentSize().height
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    if self.inLotteryPath == nil then
        self.inLotteryPath = "public/tactical/tacLotteryBg2.jpg"
    end
    local bgSp = CCSprite:create(self.inLotteryPath)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0.5,1))
    bgSp:setPosition(ccp(layerW*0.5,layerH))
    bgSp:setScale((self.dialogWidth-4)/bgSp:getContentSize().width)
    self.contentLayer:addChild(bgSp)

    local startX,endX = 100,360
    local totalTime = tacticalVoApi:getLotteryTime()
    local curX = endX - math.floor(info:getCdTs()/(totalTime/(endX - startX)))
    local shipSp = CCSprite:createWithSpriteFrameName("tacLottery_ship.png")
    shipSp:setAnchorPoint(ccp(0.5,0.5))
    shipSp:setPosition(ccp(curX, layerH - bgSp:getContentSize().height*0.5*bgSp:getScale()+4))
    self.contentLayer:addChild(shipSp)

    local mvTo=CCMoveTo:create(info:getCdTs(),ccp(endX,shipSp:getPositionY()))
    shipSp:runAction(mvTo)

    local posY = layerH - 10

    local cd = info:getCdTs()
    local cdStr = getlocal("activity_jinjiezhuangbei_2")
    if cd > 0 then
        cdStr = getlocal("tacLottery_time",{info:getCd()})
    end

    local timeCDLb = GetTTFLabel(cdStr,G_t4)
    
    self.timeCDBg =LuaCCScale9Sprite:createWithSpriteFrameName("tacLottery_titleBg_"..taskQuality..".png",CCRect(59, 14, 2, 2),function()end)
    self.timeCDBg:setContentSize(CCSizeMake(timeCDLb:getContentSize().width+20,timeCDLb:getContentSize().height+6))
    self.timeCDBg:setAnchorPoint(ccp(0.5,1))
    self.timeCDBg:setPosition(ccp(layerW/2,posY))
    self.contentLayer:addChild(self.timeCDBg)
 
    timeCDLb:setAnchorPoint(ccp(0.5,0.5))
    timeCDLb:setPosition(ccp(self.timeCDBg:getContentSize().width * 0.5,self.timeCDBg:getContentSize().height*0.5))
    self.timeCDBg:addChild(timeCDLb)
    timeCDLb:setColor(qualityColor)
    timeCDLb:setTag(1)

    posY = layerH  - bgSp:getContentSize().height * bgSp:getScale() + 40
    
    --收益提升
    local upReLb=GetTTFLabel(getlocal("tacLottery_upRe"),G_t5)

    local helpNum = tacticalVoApi:getLotteryHelperNum()
    local upValue = tacticalVoApi:getTaskRewardUp(info:getShipId(),helpNum,info:getTaskInfo())
    local upPer = string.format("%0.2f",upValue * 100).."%"
    local upReLb2=GetTTFLabel(tostring(upPer),G_t13)

    local totalW = upReLb:getContentSize().width + upReLb2:getContentSize().width + 5
    
    upReLb:setAnchorPoint(ccp(0,0.5))
    upReLb:setPosition(layerW*0.5 - totalW *0.5,posY)
    self.contentLayer:addChild(upReLb)

    upReLb2:setAnchorPoint(ccp(0,0.5))
    upReLb2:setPosition(upReLb:getPositionX() +upReLb:getContentSize().width+5,posY)
    self.contentLayer:addChild(upReLb2)

    local function rewardFun()
        tacticalVoApi:showLotteryRewardViewSDialog(self.layerNum+1)
    end
    local rewardBtn=GetButtonItem("tacLottery_reward.png","tacLottery_reward.png","tacLottery_reward.png",rewardFun)
    local rewardMenu=CCMenu:createWithItem(rewardBtn)
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardMenu:setPosition(ccp(layerW - 50, posY+40))
    self.contentLayer:addChild(rewardMenu)

    local awardLb = GetTTFLabel(getlocal("award"),G_getLS(20,16))
    awardLb:setPosition(rewardMenu:getPositionX(),rewardMenu:getPositionY() - 40)
    awardLb:setAnchorPoint(ccp(0.5, 0.5))
    self.contentLayer:addChild(awardLb)


    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local helpNum = tacticalVoApi:getLotteryHelperNum()
        local helpMax = tacticalVoApi:getHelpPlaceCfg()
        local upTb = tacticalVoApi:getTaskRewardUpTable(info:getShipId(),helpNum,info:getTaskInfo())
        local strTb = {getlocal("tacLottery_reward_upTyp1",{string.format("%.2f",upTb[2] * 100)}),getlocal("tacLottery_reward_upTyp2",{string.format("%.2f",upTb[1] * 100)}),getlocal("tacLottery_reward_upTyp3",{string.format("%.2f",upTb[3] * 100),helpNum,helpMax})}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0,0.5))
    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(upReLb2:getPositionX() + upReLb2:getContentSize().width + 10,upReLb:getPositionY())
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.contentLayer:addChild(infoMenu)

    posY = posY - 60

    local selectedBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
    selectedBg:setAnchorPoint(ccp(0.5,0.5))
    selectedBg:setPosition(layerW*0.5,posY)
    self.contentLayer:addChild(selectedBg)

    local selectedTLb = GetTTFLabelWrap(getlocal("tacLottery_selected_troop"),G_t5,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    selectedTLb:setAnchorPoint(ccp(0,0.5))
    selectedTLb:setPosition(40,posY)
    self.contentLayer:addChild(selectedTLb)

    local tId = info:getShipId()
    tId = tonumber(RemoveFirstChar(tId))
    local selectedLb = GetTTFLabel(getlocal(tankCfg[tId].name),G_t6,true)
    selectedLb:setAnchorPoint(ccp(0,0.5))
    selectedLb:setPosition(selectedTLb:getPositionX() + selectedTLb:getContentSize().width + 5,posY)
    self.contentLayer:addChild(selectedLb)

    local selectedLb2 = GetTTFLabel(info:getShipNum(),G_t5)
    selectedLb2:setAnchorPoint(ccp(0,0.5))
    selectedLb2:setPosition(selectedLb:getPositionX() + selectedLb:getContentSize().width + 5,posY)
    self.contentLayer:addChild(selectedLb2)


    posY = posY - 100
    local helpLb = GetTTFLabelWrap(getlocal("tacLottery_help"),G_t5,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    helpLb:setAnchorPoint(ccp(0,0.5))
    helpLb:setPosition(ccp(40,posY))
    self.contentLayer:addChild(helpLb)

    local max = tacticalVoApi:getHelpPlaceCfg()
    local leftW = helpLb:getPositionX() + helpLb:getContentSize().width
    local oneSpace = 160
    local posX = leftW + oneSpace * 0.5
    for i=1,max do
        local helpInfo = tacticalVoApi:getLotteryHelperByIndex(i)
        local helpStr = ""
        local playerPic
        if helpInfo then
            local helpId = helpInfo[1]
            local helpName = helpInfo[2] or ""
            local helpPic = helpInfo[3]
            local helpPic2 = nil
            local helpTid = helpInfo[4]--船Id
            local helpNum = helpInfo[5]--船数量
            helpStr = helpName
            
            playerPic = playerVoApi:getPlayerPhotoSpGroup(helpPic,helpPic2,"Icon_BG.png",nil,helpId)
        else
            helpStr = getlocal("email_zanwu")
            --ladder_unkown,noPlaneImg,questionMark_new
            playerPic = GetBgIcon("ladder_unkown.png",nil,"Icon_BG.png",60)-- CCSprite:createWithSpriteFrameName("Icon_BG.png")
        end
        playerPic:setAnchorPoint(ccp(0.5,0.5))
        playerPic:setPosition(ccp(posX,posY))
        self.contentLayer:addChild(playerPic)

        local nameLb=GetTTFLabelWrap(helpStr,G_t4,CCSizeMake(oneSpace-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0.5,0.5))
        nameLb:setPosition(ccp(posX,posY-70))
        self.contentLayer:addChild(nameLb)
        posX = posX + oneSpace
    end

    local requestTipLb=GetTTFLabelWrap(getlocal("tacLottery_requestTip"),G_t15,CCSizeMake(layerW-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    requestTipLb:setAnchorPoint(ccp(0.5,0))
    requestTipLb:setPosition(ccp(layerW*0.5,10))
    self.contentLayer:addChild(requestTipLb)
    
    posY = - 50
    if self.showLotteryInfo then
        --前往探宝
        local function overFun()
            tacticalVoApi:showLotteryDialog(self.layerNum+1)
            self:close()
        end
        local gotoItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",overFun,nil,getlocal("activity_heartOfIron_goto"),G_t8)
        gotoItem:setAnchorPoint(ccp(0.5,0.5))
        local gotoBtn=CCMenu:createWithItem(gotoItem)
        gotoBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        gotoBtn:setPosition(ccp(layerW * 0.5,posY))
        self.contentLayer:addChild(gotoBtn)
        return true
    end
    local function overSuccessFun()
        self:update()
    end
    --终止探宝
    local function overFun()
        local function sureFunc()
            if tacticalVoApi:getLotteryInfo() == nil then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_isOver"),30)
                self:close()
            else
                tacticalVoApi:endLottery(overSuccessFun)
            end
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFunc,getlocal("dialog_title_prompt"),getlocal("tacLottery_overTip"),nil,self.layerNum+1)
    end
    
    local overItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",overFun,nil,getlocal("tacLottery_over"),G_t8)
    overItem:setAnchorPoint(ccp(0.5,0.5))
    local overBtn=CCMenu:createWithItem(overItem)
    overBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    overBtn:setPosition(ccp(layerW * 0.5 - 120,posY))
    self.contentLayer:addChild(overBtn)


    --邀请团友
    local function requestFun()
        local info = tacticalVoApi:getLotteryInfo()
        if info == nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_isOver"),30)
            do return end
        end
        if tacticalVoApi:checkIfCanSendRequest() == true then
            if allianceVoApi:isHasAlliance()==true then
                --坐标发世界聊天
                local selfAlliance=allianceVoApi:getSelfAlliance()
                local channelType=selfAlliance.aid+1      
                local sender=playerVoApi:getUid()
                local senderName=playerVoApi:getPlayerName()
                local message=getlocal("tacLottery_requestMsg",{senderName})
                local params = playerVoApi:getPlayerDataForChatMsg(3,2,message)
                params["tacLotteryId"]=info:getTaskId()

                chatVoApi:sendChatMessage(channelType,sender,senderName,0,"",params)
                tacticalVoApi:resetSendChatTs()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_requestSuccess"),30)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),30)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_requestLater"),30)
        end
    end
    
    local reItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",requestFun,nil,getlocal("tacLottery_request"),G_t8)
    reItem:setAnchorPoint(ccp(0.5,0.5))
    local reBtn=CCMenu:createWithItem(reItem)
    reBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    reBtn:setPosition(ccp(layerW * 0.5 + 120,posY))
    self.contentLayer:addChild(reBtn)
    return true
end

--显示不在探宝中的界面
function tacLotterySDialog:showNoLottery()
    local taskInfo = tacticalVoApi:getLotteryTaskInfo()
    if taskInfo == nil then
        do return end
    end
    local perfectId = taskInfo[1]--推荐船配置index
    local tNum = taskInfo[2]--所需船数量
    --任务品质
    local taskQuality = tacticalVoApi:getTaskQualityByTankNum(tNum)
    local qualityColor = tacticalVoApi:getTaskQualityColor(taskQuality)

    local layerW = self.contentLayer:getContentSize().width
    local layerH = self.contentLayer:getContentSize().height

    if self.effectIndex == nil or self.effectIndex == 3 then
        self.effectIndex = 1
    else
        self.effectIndex = self.effectIndex + 1
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    if self.noLotteryPath == nil then
        self.noLotteryPath = {}
    end
    if self.noLotteryPath[self.effectIndex] == nil then
        self.noLotteryPath[self.effectIndex] = "public/tactical/tacLottery_effect"..self.effectIndex..".jpg"
    end
    local bgSp = CCSprite:create(self.noLotteryPath[self.effectIndex])
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0.5,1))
    bgSp:setPosition(ccp(layerW*0.5,layerH))
    bgSp:setScale((self.dialogWidth-4)/bgSp:getContentSize().width)
    self.contentLayer:addChild(bgSp)
    
    local posY = layerH - 10

    local taskNameLb = GetTTFLabel(getlocal("tacLottery_taskName",{getlocal("tacLottery_quality"..taskQuality)}),G_t5)
    local lbBg =LuaCCScale9Sprite:createWithSpriteFrameName("tacLottery_titleBg_"..taskQuality..".png",CCRect(59, 14, 2, 2),function()end)
    lbBg:setContentSize(CCSizeMake(taskNameLb:getContentSize().width+20,taskNameLb:getContentSize().height+6))
    lbBg:setAnchorPoint(ccp(0.5,1))
    lbBg:setPosition(ccp(layerW/2,posY))
    self.contentLayer:addChild(lbBg)

    lbBg:addChild(taskNameLb)
    taskNameLb:setAnchorPoint(ccp(0.5,0.5))
    taskNameLb:setPosition(ccp(lbBg:getContentSize().width * 0.5, lbBg:getContentSize().height * 0.5))
    taskNameLb:setColor(qualityColor)

    posY = layerH - bgSp:getContentSize().height * bgSp:getScale() + 60

    local selectedTid--玩家所选择的探宝船id
    local needGemsNum = tacticalVoApi:lotteryRefreshCost()
    --刷新
    local function refreshHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function onConfirm()
            local function callback()
                self:update()
                playerVoApi:setGems(playerVoApi:getGems()-needGemsNum)
            end
            if needGemsNum>playerVoApi:getGems() then --金币不足
                GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+1,needGemsNum)
            else
                tacticalVoApi:refreshLotteryTask(callback)
            end                
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("tender_task_refresh_prompt",{needGemsNum}),nil,self.layerNum+1)
    end
    local refreshItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",refreshHandler,nil,getlocal("dailyTaskFlush"),G_t10)
    local refreshBtn=CCMenu:createWithItem(refreshItem)
    refreshBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    refreshBtn:setPosition(ccp(layerW*0.5,posY))
    self.contentLayer:addChild(refreshBtn)

    local gemSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    gemSp:setAnchorPoint(ccp(1,0.5))
    gemSp:setPosition(ccp(refreshBtn:getPositionX()-5,refreshBtn:getPositionY() + 50))
    self.contentLayer:addChild(gemSp)

    local costLb=GetTTFLabel(tostring(needGemsNum),25)
    costLb:setAnchorPoint(ccp(0,0.5))
    costLb:setPosition(ccp(gemSp:getPositionX()+5,gemSp:getPositionY()))
    self.contentLayer:addChild(costLb)
    

    local function rewardFun()
        PlayEffect(audioCfg.mouseClick)
        -- G_showReward(vo.reward_big,self.layerNum+1,CCSizeMake(600,700),true,getlocal("ac_beerfestival_lab12"),"")
        tacticalVoApi:showLotteryRewardViewSDialog(self.layerNum+1)
    end
    local rewardBtn=GetButtonItem("tacLottery_reward.png","tacLottery_reward.png","tacLottery_reward.png",rewardFun)
    local rewardMenu=CCMenu:createWithItem(rewardBtn)
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardMenu:setPosition(ccp(layerW - 50, posY + 40))
    self.contentLayer:addChild(rewardMenu)

    local awardLb = GetTTFLabel(getlocal("tender_preview"),G_getLS(20,16))
    awardLb:setPosition(rewardMenu:getPositionX(),rewardMenu:getPositionY() - 40)
    awardLb:setAnchorPoint(ccp(0.5, 0.5))
    self.contentLayer:addChild(awardLb)

    posY = posY - 100

    local startX = 30
    local startW = G_getLS(100,130)

    local recommendTroopBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
    recommendTroopBg:setAnchorPoint(ccp(0.5,0.5))
    recommendTroopBg:setPosition(layerW*0.5,posY)
    self.contentLayer:addChild(recommendTroopBg)

    local recommendTroopLb=GetTTFLabelWrap(getlocal("tacLottery_recommend_troop"),G_t5,CCSizeMake(startW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    recommendTroopLb:setAnchorPoint(ccp(0,0.5))
    recommendTroopLb:setPosition(startX,posY)
    self.contentLayer:addChild(recommendTroopLb)

    local recommendTroopLb2=GetTTFLabel(tacticalVoApi:getPerfectShipStr(perfectId),G_t4)
    if recommendTroopLb2:getContentSize().width > 300 then
        recommendTroopLb2=GetTTFLabelWrap(tacticalVoApi:getPerfectShipStr(perfectId),G_t4,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    end
    recommendTroopLb2:setAnchorPoint(ccp(0,0.5))
    recommendTroopLb2:setPosition(recommendTroopLb:getPositionX()+recommendTroopLb:getContentSize().width+5,posY)
    self.contentLayer:addChild(recommendTroopLb2)

    local recommendTroopLb3=GetTTFLabel(tNum,G_t4)
    recommendTroopLb3:setAnchorPoint(ccp(0,0.5))
    recommendTroopLb3:setPosition(recommendTroopLb2:getPositionX()+recommendTroopLb2:getContentSize().width+5,posY)
    self.contentLayer:addChild(recommendTroopLb3)

    posY = posY - recommendTroopBg:getContentSize().height - 30
    
    
    local selectBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
    selectBg:setAnchorPoint(ccp(0.5,0.5))
    selectBg:setPosition(layerW*0.5,posY)
    self.contentLayer:addChild(selectBg)

    local selectedTLb = GetTTFLabelWrap(getlocal("tacLottery_selected_troop"),G_t5,CCSizeMake(startW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    selectedTLb:setAnchorPoint(ccp(0,0.5))
    selectedTLb:setPosition(startX,posY)
    self.contentLayer:addChild(selectedTLb)

    local selectedLb=GetTTFLabel(getlocal("email_zanwu"),G_t6,true)
    selectedLb:setAnchorPoint(ccp(0,0.5))
    selectedLb:setPosition(selectedTLb:getPositionX() + selectedTLb:getContentSize().width + 10,posY)
    self.contentLayer:addChild(selectedLb)

    local selectedLb2=GetTTFLabel("",G_t5)
    selectedLb2:setAnchorPoint(ccp(0,0.5))
    selectedLb2:setPosition(selectedLb:getPositionX()+selectedLb:getContentSize().width+5,posY)
    self.contentLayer:addChild(selectedLb2)

    posY = posY - selectBg:getContentSize().height - 30
    --收益提升
    
    local upReLb=GetTTFLabelWrap(getlocal("tacLottery_upRe"),G_t5,CCSizeMake(startW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    upReLb:setAnchorPoint(ccp(0,0.5))
    upReLb:setPosition(startX,posY)
    self.contentLayer:addChild(upReLb)

    local upValue = tacticalVoApi:getTaskRewardUp(selectedTid,0)
    local upPer = string.format("%0.2f",upValue * 100).."%"
    local upReLb2=GetTTFLabel(tostring(upPer),G_t13)
    upReLb2:setAnchorPoint(ccp(0,0.5))
    upReLb2:setPosition(upReLb:getPositionX() +upReLb:getContentSize().width+5,posY)
    self.contentLayer:addChild(upReLb2)

    posY = 50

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
            if id and tankCfg[id] and id ~= selectedTid then
                selectedTid = id
                upValue = tacticalVoApi:getTaskRewardUp(selectedTid,0)
                upPer = string.format("%0.2f",upValue * 100).."%"
                upReLb2:setString(tostring(upPer))
                selectedLb:setString(getlocal(tankCfg[id].name))
                local colcfg=colorCfg[getlocal(tankCfg[id].name)]
                if colcfg~=nil then
                    selectedLb:setColor(colcfg)
                end
                selectedLb2:setString(tNum)
                selectedLb2:setPositionX(selectedLb:getPositionX()+selectedLb:getContentSize().width+5)
            end
        end
        tacticalVoApi:showSelectFleetSmallDialog(selectedTid,tNum,self.layerNum+1,selectCallBack)
    end
    
    local selectItem=GetButtonItem("tacLottery_btn1.png","tacLottery_btn1.png","tacLottery_btn1.png",selectFun,nil,getlocal("tacLottery_select_troop"),G_t10)
    local selectBtn=CCMenu:createWithItem(selectItem)
    selectBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    selectBtn:setPosition(ccp(layerW*0.5,posY))
    self.contentLayer:addChild(selectBtn)
    
    local function lotterySuccess()
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_gotoSuccess"),30)
        self:update()
    end

    --探宝
    local function gotoFun()
        --当天的探宝次数已达上限
        if tacticalVoApi:getCanLotteryTimesToday() <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_gotoFail_1"),30)
            do return end
        end

        if selectedTid then
            tacticalVoApi:startLottery(selectedTid,lotterySuccess)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_gotoFail_2"),30)
        end
    end

    --一键派遣
    local function oneKeyFun()
        local function onConfirm()
            selectedTid = tacticalVoApi:getBestShipForLottery(perfectId,tNum)
            if selectedTid then
                gotoFun()
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_noShipForSelect"),30)
            end
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("tacLottery_oneKeyTip"),nil,self.layerNum+1)
    end
    
    posY = -50
    local oneKeyItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",oneKeyFun,nil,getlocal("tacLottery_oneKey"),G_t8)
    oneKeyItem:setAnchorPoint(ccp(0.5,0.5))
    local oneKeyBtn=CCMenu:createWithItem(oneKeyItem)
    oneKeyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    oneKeyBtn:setPosition(ccp(layerW * 0.5 - 120,posY))
    self.contentLayer:addChild(oneKeyBtn)

    --探宝    
    local gotoItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",gotoFun,nil,getlocal("tacLottery_goto"),G_t8)
    gotoItem:setAnchorPoint(ccp(0.5,0.5))
    local gotoBtn=CCMenu:createWithItem(gotoItem)
    gotoBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    gotoBtn:setPosition(ccp(layerW * 0.5 + 120,posY))
    self.contentLayer:addChild(gotoBtn)
end


function tacLotterySDialog:tick()
    if self.timeCDBg then
        local info
        if self.showLotteryInfo then
            info = self.showLotteryInfo
        else
            info = tacticalVoApi:getLotteryInfo()
        end
        if info then
            local timeCDLb = tolua.cast(self.timeCDBg:getChildByTag(1),"CCLabelTTF")
            local cd = info:getCdTs()
            if cd > 0 then
                timeCDLb:setString(getlocal("tacLottery_time",{info:getCd()}))
            else
                timeCDLb:setString(getlocal("activity_jinjiezhuangbei_2"))
            end
            if self.timeCDBg:getContentSize().width > timeCDLb:getContentSize().width+20 then
                self.timeCDBg:setContentSize(CCSizeMake(timeCDLb:getContentSize().width+20,timeCDLb:getContentSize().height+6))
                timeCDLb:setPosition(ccp(self.timeCDBg:getContentSize().width * 0.5,self.timeCDBg:getContentSize().height*0.5))
            end
        else
            self.timeCDBg = nil
            self:update()
        end
    end
end

function tacLotterySDialog:dispose()
    base:removeFromNeedRefresh(self)

    if self.inLotteryPath then
        CCTextureCache:sharedTextureCache():removeTextureForKey(self.inLotteryPath)
        self.inLotteryPath = nil
    end
    if self.noLotteryPath then
        for k,v in pairs(self.noLotteryPath) do
            if v then
                CCTextureCache:sharedTextureCache():removeTextureForKey(v)
            end
        end
        self.noLotteryPath = nil
    end
    if self.parentDialog then
        self.parentDialog:removeLotterySDialog()
        self.parentDialog = nil
    end
    self.timeCDBg = nil
    if self.contentLayer then
        self.contentLayer:removeFromParentAndCleanup(true)
        self.contentLayer = nil
    end
    self.effectIndex = nil
    self.showLotteryInfo = nil
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.isTouch=nil
    self.layerNum=nil
end
