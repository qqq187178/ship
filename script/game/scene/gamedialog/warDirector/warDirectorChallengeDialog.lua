
-- 战争指挥部 试炼挑战
warDirectorChallengeDialog=commonDialog:new()

function warDirectorChallengeDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/moreBtnImage.plist")
    spriteController:addTexture("public/moreBtnImage.pvr.ccz")
    return nc
end

function warDirectorChallengeDialog:resetTab()

    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end

    self.panelLineBg:setVisible(false)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.jpgBg=CCSprite:create("public/warDirector/warDirector_challengeBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.jpgBg:setAnchorPoint(ccp(0.5,1))
    self.jpgBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-83)
    self.bgLayer:addChild(self.jpgBg,1)

    self:initContent()

    local function refreshListener(event,data)
        if self.bgLayer~=nil then
            self:initContent()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("warDirector.challenge.refresh",refreshListener)
end

function warDirectorChallengeDialog:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(ccp(0,0))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg,2)

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {}
        for i=1,5 do
            local param = {}
            if i==1 then
                table.insert(param,warDirectorCfg.main.freeChallenge)
            elseif i==2 then
                table.insert(param,warDirectorCfg.main.levelNeed[1].."~"..(warDirectorCfg.main.levelNeed[2]-1))
                table.insert(param,warDirectorCfg.main.levelNeed[2].."~"..(warDirectorCfg.main.levelNeed[3]-1))
                table.insert(param,warDirectorCfg.main.levelNeed[3].."~"..playerVoApi:getMaxLvByKey("roleMaxLevel"))
            end
            table.insert(tabStr,getlocal("warDirect_challengeInfo"..i,param))
        end
        local titleStr=getlocal("shuoming")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,25)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11,nil,nil)
    infoItem:setAnchorPoint(ccp(0,1))
    infoItem:setPosition(40,G_VisibleSizeHeight-G_is5x(135,105))

    local infoBtn=CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(0,0)
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.contentBg:addChild(infoBtn,3)

    local topDescLb = GetTTFLabelWrap(getlocal("warDirect_challengeDesc",{(warDirectorCfg.main.attrReduceRate*100).."%%"}),G_getLS(23,20),CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    topDescLb:setAnchorPoint(ccp(0,0.5))
    topDescLb:setPosition(infoItem:getPositionX()+infoItem:getContentSize().width+15,infoItem:getPositionY()-infoItem:getContentSize().height/2)
    self.contentBg:addChild(topDescLb,3)

    self.pointLb = GetTTFLabelWrap(getlocal("warDirect_challengePoint",{warDirectorVoApi:getChallengePoint()}),23,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.pointLb:setAnchorPoint(ccp(0,1))
    self.pointLb:setPosition(100,topDescLb:getPositionY()-topDescLb:getContentSize().height/2-15)
    self.contentBg:addChild(self.pointLb)

    local function showTargetHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if allianceVoApi:isHasAlliance()==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),28)
            do return end
        end
        warDirectorVoApi:showAllianceRewardSmallDialog(self.layerNum+1,self)
    end
    self.rewardItem = GetButtonItem6("miniGame_rewardIcon.png",showTargetHandler)
    self.rewardItem:setAnchorPoint(ccp(1,1))
    self.rewardItem:setPosition(G_VisibleSizeWidth-30,infoItem:getPositionY())

    local redPointSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
    redPointSp:setAnchorPoint(ccp(0.5,0.5))
    redPointSp:setScale(1.2)
    redPointSp:setPosition(self.rewardItem:getContentSize().width-20,self.rewardItem:getContentSize().height-10)
    self.rewardItem:addChild(redPointSp)
    redPointSp:setTag(111)
    local flag = false--是否有待领取的军团奖励
    local pointTotal = warDirectorVoApi:getChallengeAPoint()
    for i=1,SizeOfTable(warDirectorCfg.alliance) do
        if pointTotal >= warDirectorCfg.alliance[i].scoreNeed and warDirectorVoApi:getAPointRewardFlag(i)==0 then
            flag = true
            break
        end
    end
    redPointSp:setVisible(flag)

    local btnMenu = CCMenu:createWithItem(self.rewardItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(btnMenu)

    local cellHegiht = G_is5x(150,130)
    local posX = 20
    local posY = math.min(self.rewardItem:getPositionY()-self.rewardItem:getContentSize().height-G_is5x(30,10),self.pointLb:getPositionY()-self.pointLb:getContentSize().height-G_is5x(30,10))
    local challengeList = warDirectorVoApi:getChallengeList()
    for k,v in pairs(challengeList) do

        local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("warDirect_challengeCell.png",CCRect(20,20,2,2),function()end)
        cellBg:setContentSize(CCSizeMake(275,cellHegiht))
        cellBg:setAnchorPoint(ccp(0,1))
        cellBg:setPosition(posX+((k+1)%2)*G_VisibleSizeWidth/2,posY)
        self.contentBg:addChild(cellBg)

        if k%2==0 then
            posY = posY - cellBg:getContentSize().height - 20
        end

        local function showFormInfo()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            warDirectorVoApi:showChallengeTroopInfoSmallDialog(self.layerNum+1,self,k)
        end

        local fleetKey = warDirectorVoApi:getFormTroopFirstFleetKey(k)
        local fleetCfg = G_getFleetCfgByKey(fleetKey)
        local fleetIcon = LuaCCSprite:createWithSpriteFrameName(fleetCfg.icon,showFormInfo)
        fleetIcon:setAnchorPoint(ccp(0,0.5))
        fleetIcon:setPosition(15,cellBg:getContentSize().height/2)
        fleetIcon:setScale((cellHegiht-40)/fleetIcon:getContentSize().height)
        fleetIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        cellBg:addChild(fleetIcon)

        local challengeCfg = warDirectorVoApi:getChallengeCfg(k)
        if challengeCfg then
            local diff = warDirectorVoApi:getChallengeDifficult(challengeCfg.difficult)
            local posX = cellBg:getContentSize().width*3/4-5
            if diff>3 then
                local num = diff-3
                local posXTb = G_getIconSequencePosx(2,28,posX,num)
                for k=1,num do
                    local diffSp = CCSprite:createWithSpriteFrameName("warDirect_challenge4.png")
                    diffSp:setAnchorPoint(ccp(0.5,0.5))
                    diffSp:setPosition(posXTb[k],fleetIcon:getPositionY()+fleetIcon:getContentSize().height*fleetIcon:getScale()/2-25)
                    cellBg:addChild(diffSp)
                end
            else
                local diffSp = CCSprite:createWithSpriteFrameName("warDirect_challenge"..diff..".png")
                diffSp:setAnchorPoint(ccp(0.5,0.5))
                diffSp:setPosition(posX,fleetIcon:getPositionY()+fleetIcon:getContentSize().height*fleetIcon:getScale()/2-25)
                cellBg:addChild(diffSp)
            end
            local function fightHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if warDirectorVoApi:getLeftChallengeTimes()<=0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warDirect_challengeTimesPrompt"),30)
                    do return end
                end
                warDirectorVoApi:showSetTroopDialog(self.layerNum+1,k)
            end
            local fightItem=GetButtonItem("aD_small_btn.png","aD_small_btn_down.png","aD_small_btn_down.png",fightHandler,nil,getlocal("alliance_challenge_fight"),G_getLS(22,12))
            fightItem:setAnchorPoint(ccp(0.5,0))
            fightItem:setPosition(posX,25)

            local showFormItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showFormInfo,11,nil,nil)
            showFormItem:setAnchorPoint(ccp(1,0))
            showFormItem:setPosition(fleetIcon:getPositionX()+fleetIcon:getContentSize().width*fleetIcon:getScale()-9,fleetIcon:getPositionY()-fleetIcon:getContentSize().height*fleetIcon:getScale()/2+9)
            showFormItem:setScale(0.6)

            local cellMenu=CCMenu:createWithItem(fightItem)
            cellMenu:addChild(showFormItem)
            cellMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            cellMenu:setPosition(ccp(0,0))
            cellBg:addChild(cellMenu)
        end
    end

    posY = posY - 5
    local challengeLvLb = GetTTFLabelWrap(warDirectorVoApi:getChallengeLvStr(),G_getLS(23,20),CCSizeMake(270,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    challengeLvLb:setAnchorPoint(ccp(0,1))
    challengeLvLb:setPosition(posX,posY)
    self.contentBg:addChild(challengeLvLb)

    posY = posY - challengeLvLb:getContentSize().height - 25

    local challengeNumFontLb = GetTTFLabelWrap(getlocal("super_weapon_challenge_num"),G_getLS(23,20),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    challengeNumFontLb:setAnchorPoint(ccp(0,1))
    challengeNumFontLb:setPosition(posX,posY)
    self.contentBg:addChild(challengeNumFontLb)

    local challengeNumLb = GetTTFLabel(warDirectorVoApi:getLeftChallengeTimes().."/"..warDirectorVoApi:getChallengeMaxTimes(),G_getLS(23,20))
    challengeNumLb:setAnchorPoint(ccp(0,0.5))
    challengeNumLb:setPosition(challengeNumFontLb:getPositionX()+challengeNumFontLb:getContentSize().width,challengeNumFontLb:getPositionY()-challengeNumFontLb:getContentSize().height/2)
    if warDirectorVoApi:getLeftChallengeTimes()<=0 then
        challengeNumLb:setColor(G_ColorRedFlower)
    else
        challengeNumLb:setColor(G_ColorWhite)
    end
    self.contentBg:addChild(challengeNumLb)

    local function buyTimesHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if warDirectorVoApi:checkCanBuyChallengeTimes()==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warDirect_buyTimesPrompt"),30)
            do return end
        end
        local costGems = warDirectorVoApi:getChallengeBuyTimesCost()
        local function confirm()
            local function callBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),30)
                    if self.bgLayer and challengeNumLb then
                        challengeNumLb:setString(warDirectorVoApi:getLeftChallengeTimes().."/"..warDirectorVoApi:getChallengeMaxTimes())
                        if warDirectorVoApi:getLeftChallengeTimes()<=0 then
                            challengeNumLb:setColor(G_ColorRedFlower)
                        else
                            challengeNumLb:setColor(G_ColorWhite)
                        end
                    end
                    playerVoApi:setGems(playerVoApi:getGems()-costGems)
                end
            end
            socketHelper:warDirectorBuyChallengeTimes(callBack,costGems)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("championshipWar_second_tip_des",{costGems}),nil,self.layerNum+1)
    end
    local buyTimesItem=GetButtonItem("addMoreBtn.png","addMoreBtnDown.png","addMoreBtnDown.png",buyTimesHandler)
    buyTimesItem:setScale(40/buyTimesItem:getContentSize().height)
    buyTimesItem:setAnchorPoint(ccp(0,0.5))
    buyTimesItem:setPosition(challengeNumLb:getPositionX()+challengeNumLb:getContentSize().width+10,challengeNumLb:getPositionY())
    local operateBtn=CCMenu:createWithItem(buyTimesItem)
    operateBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    operateBtn:setPosition(0,0)
    self.contentBg:addChild(operateBtn)

    local function recordHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        warDirectorVoApi:showRecordDialog(self.layerNum+1)
    end
    local recordItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",recordHandler,nil,getlocal("warDirect_challengeRecord"),G_getLS(25,22))
    recordItem:setAnchorPoint(ccp(0,0))
    recordItem:setPosition(G_VisibleSizeWidth/2,challengeLvLb:getPositionY()-80)
    recordItem:setScale(0.75)
    operateBtn:addChild(recordItem)

    local function refreshHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function confirm()
            local function callBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),30)
                    self:initContent()
                    playerVoApi:setGems(playerVoApi:getGems()-warDirectorCfg.main.refreshPrice)
                end
            end
            socketHelper:warDirectorChanglleRefresh(callBack)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("championshipWar_second_tip_des",{warDirectorCfg.main.refreshPrice}),nil,self.layerNum+1)
    end
    local refreshItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",refreshHandler,nil,getlocal("dailyTaskFlush"),G_getLS(25,22))
    refreshItem:setAnchorPoint(ccp(0,0))
    refreshItem:setPosition(recordItem:getPositionX()+recordItem:getContentSize().width+10,recordItem:getPositionY())
    refreshItem:setScale(0.75)
    operateBtn:addChild(refreshItem)

    local gemsIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemsIcon:setAnchorPoint(ccp(1,0))
    gemsIcon:setPosition(refreshItem:getPositionX()+refreshItem:getContentSize().width*refreshItem:getScale()/2,refreshItem:getPositionY()+refreshItem:getContentSize().height*refreshItem:getScale()+4)
    gemsIcon:setScale(45/gemsIcon:getContentSize().height)
    self.contentBg:addChild(gemsIcon)

    local gemsCostLb = GetTTFLabel(warDirectorCfg.main.refreshPrice,G_getLS(23,20))
    gemsCostLb:setAnchorPoint(ccp(0,0.5))
    gemsCostLb:setPosition(gemsIcon:getPositionX(),gemsIcon:getPositionY()+gemsIcon:getContentSize().height*gemsIcon:getScale()/2)
    self.contentBg:addChild(gemsCostLb)

    posY = posY - challengeNumFontLb:getContentSize().height - 20

    posY = posY - G_is5x(30,10)


    posY = math.min(cellHegiht*2+100,posY)

    local titleBg = CCSprite:createWithSpriteFrameName("aD_bgTitle.png")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(G_VisibleSizeWidth/2,posY)
    local titleBgScale = G_VisibleSizeWidth/titleBg:getContentSize().width
    titleBg:setScale(titleBgScale)
    self.contentBg:addChild(titleBg)
    self.jpgBg:setScaleY((self.jpgBg:getPositionY()-posY)/self.jpgBg:getContentSize().height)

    local titleLb = GetTTFLabelWrap(getlocal("warDirect_challengeTask"),G_getLS(23,20),CCSizeMake(270,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(titleBg:getContentSize().width/2+8,titleBg:getContentSize().height/2)
    titleBg:addChild(titleLb)

    posY = posY - titleBg:getContentSize().height - 10

    for k,v in pairs(warDirectorCfg.main.battleWin) do
        local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("warDirect_challengeCell.png",CCRect(20,20,2,2),function()end)
        cellBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-50,cellHegiht))
        cellBg:setAnchorPoint(ccp(0.5,1))
        cellBg:setPosition(G_VisibleSizeWidth/2,posY)
        self.contentBg:addChild(cellBg)

        posY = posY - cellBg:getContentSize().height - G_is5x(15,5)

        local rewardCfg = warDirectorCfg.main.gift[k]
        rewardCfg = FormatItem(rewardCfg)
        local rewardNum = #rewardCfg
        local posXTb = G_getIconSequencePosx(1,110,15,rewardNum)
        for kk,vv in pairs(rewardCfg) do
            local iconSp = G_getItemIcon(vv,90,true,self.layerNum+1,nil,nil,nil,nil,nil,true)
            iconSp:setAnchorPoint(ccp(0,0.5))
            iconSp:setPosition(posXTb[kk],cellBg:getContentSize().height/2)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-6)
            cellBg:addChild(iconSp)
        end
        
        local taskDescLb = GetTTFLabelWrap(getlocal("warDirect_challengeTaskDesc",{warDirectorVoApi:getChallengeTimes(),v}),G_getLS(G_t5,18),CCSizeMake(110,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        taskDescLb:setAnchorPoint(ccp(0,0.5))
        taskDescLb:setPosition((posXTb[rewardNum] or 0)+100,cellBg:getContentSize().height/2)
        if warDirectorVoApi:getChallengeTimes()<v then
            taskDescLb:setColor(G_ColorRedFlower)
        end
        cellBg:addChild(taskDescLb)

        local function rewardHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if warDirectorVoApi:getChallengeTimes()<v then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warDirect_challengeTimesRewardPrompt"),30)
                do return end
            end
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                    for k,v in pairs(rewardCfg) do
                        G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num))
                    end
                    G_showRewardTip(rewardCfg,true)
                    self:initContent()
                end
            end
            socketHelper:warDirectorChallengeTimesReward(requestCallBack,k)
        end
        local btnStr = getlocal("daily_scene_get")
        if warDirectorVoApi:getChallengeTimesRewardFlag(k)==1 then
            btnStr = getlocal("activity_hadReward")
        end
        local rewardItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",rewardHandler,nil,btnStr,G_getLS(25,22))
        rewardItem:setAnchorPoint(ccp(1,0.5))
        rewardItem:setPosition(cellBg:getContentSize().width-15,cellBg:getContentSize().height/2)
        rewardItem:setScale(0.75)
        if warDirectorVoApi:getChallengeTimesRewardFlag(k)==1 then
            rewardItem:setEnabled(false)
        end
        
        local rewardBtn = CCMenu:createWithItem(rewardItem)
        rewardBtn:setTouchPriority(-(self.layerNum-1)*20-6)
        rewardBtn:setPosition(0,0)
        cellBg:addChild(rewardBtn)
    end
end

function warDirectorChallengeDialog:updateRewardTip()
    if self.rewardItem then
        local redPointSp = tolua.cast(self.rewardItem:getChildByTag(111),"CCSprite")
        if redPointSp then
            local flag = false--是否有待领取的军团奖励
            local pointTotal = warDirectorVoApi:getChallengeAPoint()
            for i=1,SizeOfTable(warDirectorCfg.alliance) do
                if pointTotal >= warDirectorCfg.alliance[i].scoreNeed and warDirectorVoApi:getAPointRewardFlag(i)==0 then
                    flag = true
                    break
                end
            end
            redPointSp:setVisible(flag)
        end
    end
end

function warDirectorChallengeDialog:tick()
    if warDirectorVoApi:checkIsToday()==false then
        local function initCallBack()
            self:initContent()
        end
        warDirectorVoApi:requestInitData(initCallBack)
    end
end

function warDirectorChallengeDialog:dispose()

    eventDispatcher:removeEventListener("warDirector.challenge.refresh",self.refreshListener)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil

    spriteController:removePlist("public/moreBtnImage.plist")
    spriteController:removeTexture("public/moreBtnImage.pvr.ccz")
end
