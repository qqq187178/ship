-- 携友共进 组队界面
acXygjTeamDialog=commonDialog:new()

function acXygjTeamDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.jobType = 0 -- 队长=1 队员=2
    nc.teamStatus = nil -- 组队中=1 开始倒计时=2 已开始=3 已结束=4

    nc.maxUserNum = 0 -- 最大玩家数
    nc.userMenu = nil
    nc.userDataList = {} -- 当前显示的玩家数据，用于数据更新的判断依据

    nc.cardSpList = {} -- 所有牌的精灵

    nc.pauseRefresh = true -- 暂停所有刷新逻辑
    nc.cardDelayTime = {}

    nc.cardRefreshFlag = nil

    G_ap("public/acXygj/acXygjImage")
    G_ap("public/acXygj/acXygjImage2")
    G_ap("public/acXygj/acXygjImage3")
    return nc
end

function acXygjTeamDialog:dispose()
    base.pauseSync = false
    eventDispatcher:removeEventListener("acxygj.team.refresh",self.refreshListener)
    base:removeFromNeedRefresh(self)
    self=nil
    G_rp("public/acXygj/acXygjImage")
    G_rp("public/acXygj/acXygjImage2")
    G_rp("public/acXygj/acXygjImage3")
end

function acXygjTeamDialog:initTableView()

    base.pauseSync = true

    if self:checkCanRefresh() == false then
        do return end
    end

    self:initContent()

    local function refreshListener(event,data)
        if self:checkCanRefresh() == false then
            do return end
        end
        if self.pauseRefresh == true then
            do return end
        end
        self:eventRefreshHandler(data)
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("acxygj.team.refresh",refreshListener)
end

function acXygjTeamDialog:initContent()

    self.panelLineBg:setVisible(false)

    self.contentBg = CCLayer:create()
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    self.teamStatus = acXygjVoApi:getTeamStatus()

    if self.teamStatus then
        if self.teamStatus > 2 then
            self:showCardContent()
        else
            self:initRewardContent()
            self:initUserList()
        end
    end

    self.pauseRefresh = nil

    acXygjVoApi:setLastTeamSyncTime()
    base:addNeedRefresh(self)
end

function acXygjTeamDialog:initRewardContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.contentBg) == true then
        do return end
    end

    self.rewardLayer = CCLayer:create()
    self.rewardLayer:setAnchorPoint(ccp(0,0))
    self.rewardLayer:setPosition(0,0)
    self.contentBg:addChild(self.rewardLayer, 1)

    G_addSp_noPlist(self.rewardLayer, "public/acXygj/acXygj_mainBg.jpg", ccp(G_SW/2, G_SH-75), {anchorCcp=ccp(0.5, 1), childNum=1})
    G_addOneEff(self.rewardLayer, ccp(G_SW*0.5, G_SH-70), 10, "acXygj_mainEffect", {blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 1), delay = 0.1, scale = 2, childNum=1})

    local vo=acXygjVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.rewardLayer,ccp(G_SW*0.5,G_SH-120),timeStr,23,{anchorCcp=ccp(0.5,0.5)})

    local paramTb={nil, {acXygjVoApi:getJobLotteryNum(1),acXygjVoApi:getJobLotteryNum(2)}}
    G_addInfoBtn(self.rewardLayer, self.layerNum, ccp(G_SW-50, G_SH-120), 3, "acXygj_info",{anchorCcp=ccp(0.5,0.5), paramTb=paramTb})

    local startPosY = 225
    if G_isIphoneX() == true then
        startPosY = 300
    elseif G_isIphone5() == false then
        startPosY = 200
    end

    local rewardBgSp = G_addScale9Sp(self.rewardLayer, ccp(G_SW*0.5,startPosY), "acXygj_contentBg.png", CCRect(0,35,613,1), CCSizeMake(613,250), {anchorCcp=ccp(0.5,0), childNum=1})
    G_addWrapLb(rewardBgSp, ccp(G_getW(rewardBgSp)/2, G_getH(rewardBgSp)-14), getlocal("acXygj_selectReward"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    G_addWrapLb(rewardBgSp, ccp(G_getW(rewardBgSp)/2, G_getH(rewardBgSp)-40), getlocal("acXygj_selectRewardDesc"), G_getLS(20,16), 560, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})

    local chooseNum = acXygjVoApi:getCfg("chooseNums")
    local rewardPosXTb = G_getIconSequencePosx(2,135,G_SW/2,chooseNum)
    for rwdIdx = 1, chooseNum, 1 do
        local rwdBgSp = G_addSp(self.rewardLayer, ccp(rewardPosXTb[rwdIdx],startPosY+85), "acXygj_rewardBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        local selectIdx = acXygjVoApi:getSelectRewardIdx(rwdIdx)
        if selectIdx ~= nil then
            local rwdItem = acXygjVoApi:getBigRewardByIdx(selectIdx)
            local iconWidth = 100
            rwdBgSp:setOpacity(0)
            G_addItem(rwdBgSp, self.layerNum, getCenterPoint(rwdBgSp), iconWidth, rwdItem, {isShowNum=true, anchorCcp=ccp(0.5,0.5)})
        end
    end

    local function quitTeamHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if acXygjVoApi:getTeamStatus() ~= 1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acXygj_joinTeamPrompt6"),28)
            do return end
        end
        local function confirm()
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                    acXygjVoApi:updateSpecialData(sData.data.xygj)
                    local layerNum = self.layerNum + 1
                    self:close()
                    acXygjVoApi:showMainDialog(layerNum)
                end
            end
            socketHelper:xygj_teamQuit(requestCallBack)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("acXygj_joinTeamPrompt3"),nil,self.layerNum+1)
    end
    G_addBtn(self.rewardLayer, self.layerNum, ccp(20,G_SH-190), nil, "acXygj_quitBtn.png", "acXygj_quitBtn.png", quitTeamHandler, {touchNum=6, childNum=3})
    G_addWrapLb(self.rewardLayer, ccp(71, G_SH-205), getlocal("exit"), G_getLS(20,16), 100, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
end

function acXygjTeamDialog:initUserList()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.contentBg) == true then
        do return end
    end

    self.userLayer = CCLayer:create()
    self.userLayer:setAnchorPoint(ccp(0,0))
    self.userLayer:setPosition(0,0)
    self.contentBg:addChild(self.userLayer, 2)

    local userListBg = G_addSp(self.userLayer, ccp(G_SW/2,10), "acXygj_userListBg.png", {anchorCcp=ccp(0.5,0), childNum=1, noTouch=true})

    self.timeLb = G_addLb(userListBg,ccp(G_getW(userListBg)*0.5,G_getH(userListBg)+5),"",G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    self.maxUserNum = acXygjVoApi:getCfg("nums")
    local startPosX = 40
    local userPosXTb = G_getIconSequencePosx(1, (G_getW(userListBg)-startPosX)/self.maxUserNum, startPosX, self.maxUserNum)

    self.userMenu = CCMenu:create()
    self.userMenu:setPosition(0,0)
    self.userMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    userListBg:addChild(self.userMenu)

    local function clickUserHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if acXygjVoApi:getTeamStatus() ~= 1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acXygj_joinTeamPrompt6"),28)
            do return end
        end

        if acXygjVoApi:getTeamKey() then
            local job = tag==101 and 1 or 2
            local message=getlocal("acXygj_joinTeamPrompt4",{getlocal("acXygj_job"..job)})
            local tipStr=getlocal("send_share_sucess",{""})
            local params = {}
            params.acXygjData = { key = acXygjVoApi:getTeamKey(), job = job}
            G_shareHandler(nil,message,tipStr,self.layerNum+1,nil,params)
        end
    end

    for userIdx = 1, self.maxUserNum, 1 do
        local userItemBg = GetButtonItem6("acXygj_userBg.png",clickUserHandler,getlocal("unionDrill_invite"),G_getLS(20,16),11,125,1,true)
        userItemBg:setAnchorPoint(ccp(0,1))
        userItemBg:setPosition(userPosXTb[userIdx], G_getH(userListBg)-25)
        self.userMenu:addChild(userItemBg)
        userItemBg:setTag(100+userIdx)
        local btnLb = tolua.cast(userItemBg:getChildByTag(11),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(G_newGuideFontColor)
        end
        if userIdx == 1 then -- 第一位是队长，添加队长标识
            local flagSp = G_addSp(userItemBg, ccp(G_getW(userItemBg)+2,G_getH(userItemBg)+1), "acXygj_captain.png", {anchorCcp=ccp(1,1), childNum=5, tag=12, noTouch=true})
            flagSp:setVisible(false)
        end
    end

    self:refreshAllUser()
end

function acXygjTeamDialog:refreshAllUser()
    for userIdx = 1, self.maxUserNum, 1 do
        base:setWait()
        self:refreshUserByIdx(userIdx)
        base:cancleWait()
    end
end

function acXygjTeamDialog:refreshUserByIdx(userIdx)
    if self:checkCanRefresh() == false then
        do return end
    end
    if G_isNull(self.userMenu) == true then
        do return end
    end
    local userItemBg = self.userMenu:getChildByTag(100+userIdx)
    if userItemBg == nil then
        do return end
    end
    local userData = acXygjVoApi:getUserData(userIdx) 
    if userData then -- 该位置有人
        if userItemBg:getChildByTag(21) == nil then -- 没显示玩家头像
            self.userDataList[userIdx] = userData
            self:addUser(userItemBg,userIdx)
        else
            -- 显示了，但是换人了
            if self.userDataList[userIdx] and G_checkIsSameNumber(self.userDataList[userIdx][1], userData[1]) == false then
                self.userDataList[userIdx] = userData
                self:removeUser(userItemBg)
                self:addUser(userItemBg,userIdx)
            end
        end
    else
        -- 该位置没人，但是有头像
        if userItemBg:getChildByTag(21) ~= nil then
            self:removeUser(userItemBg)
        end
    end
end

-- 其他人选择牌  头像来一个盖戳的特效
function acXygjTeamDialog:addScaleAction(target,iconWidth)
    local scale1 = iconWidth ~= nil and (iconWidth+25)/G_getW(target) or 1.25
    local scale2 = iconWidth ~= nil and iconWidth/G_getW(target) or 1
    local scaleAction1 = CCScaleTo:create(0.15, scale1, scale1)
    local scaleAction2 = CCScaleTo:create(0.07, scale2, scale2)
    local seq = G_getActionSequence({scaleAction1,scaleAction2})
    target:runAction(seq)
end

function acXygjTeamDialog:addUser(parent,userIdx,x,y,iconWidth,chooseFlag)
    if G_isNull(parent) then
        do return end
    end
    local userData = acXygjVoApi:getUserData(userIdx)
    if userData then
        if parent.setEnabled then
            parent:setEnabled(false)
        end

        if chooseFlag == true and G_checkIsSameNumber(userData[1], playerVoApi:getUid()) == true and parent:getChildByTag(32) == nil then
            local flagSp = G_addSp(parent, ccp(G_getW(parent)/2,G_getH(parent)/2), "acXygj_selfFlag.png", {noTouch=true, tag=33, anchorCcp=ccp(0.5,0.5), childNum=10})
            G_addWrapLb(parent, ccp(G_getW(parent)/2, 10), getlocal("choosed"), G_getLS(26,20), 150, {isBold=true, tag=32, fColor=G_newGuideFontColor2, anchorCcp=ccp(0.5,0), childNum=1, lbType="center", lbTypeV="bottom"})
            self:addScaleAction(flagSp,100)
        else
            local params = {}
            params.headWidth = iconWidth or 85
            params.posX = x or 8
            params.posY = y or (parent:getContentSize().height-5)
            params.parent = parent
            params.pic = userData[3]
            params.border = userData[4]
            params.add = userData[5]
            local photoBg,photoSp,photoBoxSp,addSp = G_addPhotoCommon(params)
            photoBg:setTag(21)
            photoSp:setTag(22)
            if photoBoxSp then
                photoBoxSp:setTag(23)
            end
            if addSp then
                addSp:setTag(24)
            end
            if chooseFlag == true then
                self:addScaleAction(photoBg,iconWidth)
                self:addScaleAction(photoSp,iconWidth)
                if photoBoxSp then
                    self:addScaleAction(photoBoxSp)
                end
                if addSp then
                    self:addScaleAction(addSp)
                end
            end
        end

        -- 玩家名字 没玩家显示 邀请
        local nameLb = tolua.cast(parent:getChildByTag(11),"CCLabelTTF")
        if nameLb then
            nameLb:setString(getlocal("crossDrill_serverId",{userData[8]}).."\n"..acXygjVoApi:getUserName(userData))
        end

        -- 队长标识
        local flagSp = tolua.cast(parent:getChildByTag(12),"CCSprite")
        if flagSp then
            flagSp:setVisible(true)
        end

        -- 卡牌的问号
        local unkownSp = tolua.cast(parent:getChildByTag(31),"CCSprite")
        if unkownSp then
            unkownSp:removeFromParentAndCleanup(true)
        end
    end
end

function acXygjTeamDialog:removeUser(parent)
    if G_isNull(parent) then
        do return end
    end
    for k = 1, 4, 1 do
        local target = parent:getChildByTag(20+k)
        if target and G_isNull(target) == false then
            target:removeFromParentAndCleanup(true)
            target = nil
        end

        if parent.setEnabled then
            parent:setEnabled(true)
        end

        local nameLb = tolua.cast(parent:getChildByTag(11),"CCLabelTTF")
        if nameLb then
            nameLb:setString(getlocal("unionDrill_invite"))
        end

        local flagSp = tolua.cast(parent:getChildByTag(12),"CCSprite")
        if flagSp then
            flagSp:setVisible(false)
        end

        -- 卡牌的问号
        local unkownSp = tolua.cast(parent:getChildByTag(31),"CCSprite")
        if unkownSp then
            unkownSp:removeFromParentAndCleanup(true)
        end

        -- 已选择文字
        local choosedLb = tolua.cast(parent:getChildByTag(32),"CCLabelTTF")
        if choosedLb then
            choosedLb:removeFromParentAndCleanup(true)
        end

        -- 自己选的标识
        local selfFlagSp = tolua.cast(parent:getChildByTag(33),"CCSprite")
        if selfFlagSp then
            selfFlagSp:removeFromParentAndCleanup(true)
        end
    end

end

function acXygjTeamDialog:showCardContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.contentBg) == true then
        do return end
    end

    self.pauseRefresh = true
    self.cardDelayTime = {}

    self.contentBg:removeAllChildrenWithCleanup(true)
    self.rewardLayer = nil
    self.userLayer = nil

    self.cardLayer = CCLayer:create()
    self.cardLayer:setAnchorPoint(ccp(0,0))
    self.cardLayer:setPosition(0,0)
    self.contentBg:addChild(self.cardLayer, 3)

    local bgWidth, bgHeight = G_SW, G_SH-75

    G_addSp_noPlist(self.cardLayer, "public/acXygj/acXygj_teamBg.jpg", ccp(G_SW/2, bgHeight), {anchorCcp=ccp(0.5, 1), childNum=1})
    
    local timeBg = G_addSp(self.cardLayer, ccp(bgWidth/2,bgHeight-20), "acXygj_timeBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})
    self.timeLb = G_addWrapLb(timeBg, ccp(G_getW(timeBg)/2, G_getH(timeBg)/2), acXygjVoApi:getTeamStatusStr(), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    self.choosedNumLb = G_addWrapLb(self.cardLayer, ccp(bgWidth-180, bgHeight-70), "", G_getLS(22,18), 170, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

    local viewHeight = G_SH - 75
    local yDiff1, yDiff2 = 0.059, 0.0205
    if G_isIphoneX() or G_isIphone5() then
        yDiff1 = 0.06
        yDiff2 = 0.02
    end
    local posTb = {
        ccp(G_SW*0.2, viewHeight*0.75), ccp(G_SW*0.5, viewHeight*(0.8+yDiff1)), ccp(G_SW*0.8, viewHeight*0.75), 
        ccp(G_SW*0.2, viewHeight*0.5),  ccp(G_SW*0.5, viewHeight*(0.6+yDiff2)), ccp(G_SW*0.8, viewHeight*0.5), 
        ccp(G_SW*0.2, viewHeight*0.25), ccp(G_SW*0.5, viewHeight*(0.4-yDiff2)), ccp(G_SW*0.8, viewHeight*0.25), 
                                        ccp(G_SW*0.5, viewHeight*(0.2-yDiff1)),
    }

    local function clickCardHandler(p1,p2,tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:selectCardHandler(tag-100)
    end

    local posYDiff = 0
    if G_isIphoneX() == false and G_isIphone5() == false then
        posYDiff = 15
    end
    for cardIdx = 1, 10, 1 do
        local cardBgSp = G_addTouchSprite(self.cardLayer, ccp(posTb[cardIdx].x, posTb[cardIdx].y-posYDiff), "acXygj_card1.png", {tag=100+cardIdx, layerNum=self.layerNum, callFun=clickCardHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
        self.cardSpList[cardIdx] = cardBgSp

        G_addSp(cardBgSp, ccp(G_getW(cardBgSp)/2+2,G_getH(cardBgSp)/2), "acXygj_unkown.png", {tag=31, anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true})
    end

    self:refreshAllCard()
end

function acXygjTeamDialog:refreshAllCard(actionFlag)
    base:setWait()
    for cardIdx = 1, 10, 1 do
        self:refreshCard(cardIdx,actionFlag)
    end
    base:cancleWait()
end

function acXygjTeamDialog:refreshCard(cardIdx, actionFlag)
    if self:checkCanRefresh() == false then
        do return end
    end
    if G_isNull(self.cardLayer) == true then
        do return end
    end
    local cardBgSp = self.cardSpList[cardIdx]
    if cardBgSp and G_isNull(cardBgSp) == false then

        local status = acXygjVoApi:getTeamStatus()
        -- 选牌阶段
        if status == 3 then

            local iconWidth = 100
            local x = G_getW(cardBgSp)/2 - iconWidth/2
            local y = G_getH(cardBgSp)/2 + iconWidth/2

            local userIdx = acXygjVoApi:getCardUserIdx(cardIdx)

            -- 此牌有玩家选择
            if userIdx ~= nil and cardBgSp:getChildByTag(21) == nil then
                self:addUser(cardBgSp,userIdx,x,y,iconWidth,true)
            end

            if self.choosedNumLb and G_isNull(self.choosedNumLb) == false then
                local chooseFlag, chooseLeftNum = acXygjVoApi:checkCanSelectCard()
                self.choosedNumLb:setString(getlocal("acXygj_chooseNum",{chooseLeftNum}))
            end
        elseif status == 4 then -- 已开奖
            local userIdx = acXygjVoApi:getCardUserIdx(cardIdx)
            if userIdx then
                local reward, poolKey = acXygjVoApi:getCardRewardByUserIdx(userIdx,cardIdx)

                -- 大奖和普通将 翻牌特效不同
                local showPicName, picNum = "acXygj_cardEff1", 10
                local showPicName2, picNum2 = nil, nil
                if acXygjVoApi:checkIsBigReward(poolKey) == true then
                    showPicName = "acXygj_cardEff2"
                    picNum = 15
                    showPicName2 = "acXygj_cardEff3"
                    picNum2 = 10
                end

                local function showFunc()
                    if self.choosedNumLb and G_isNull(self.choosedNumLb) == false then
                        self.choosedNumLb:removeFromParentAndCleanup(true)
                        self.choosedNumLb = nil
                    end

                    self:removeUser(cardBgSp)

                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acXygj_card2.png")
                    cardBgSp:setDisplayFrame(frame)

                    local iconWidth = 65
                    local x = G_getW(cardBgSp)/2 - iconWidth/2
                    local y = G_getH(cardBgSp) - 10
                    self:addUser(cardBgSp,userIdx,x,y,iconWidth)

                    if reward then
                        G_addItem(cardBgSp, self.layerNum, ccp(85,67), 100, reward, {touchNum=6,isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=3})
                    end

                    if G_checkIsSameNumber(userIdx, acXygjVoApi:getMyUserIdxInTeam()) == true then
                        acXygjVoApi:displayReward(userIdx,cardIdx)
                        G_addSp(cardBgSp, ccp(5,5), "acXygj_selfFlag.png", {scale=0.5, noTouch=true, anchorCcp=ccp(0,0), childNum=10})
                    end

                    if showPicName2 then
                        G_addOneEff(cardBgSp, ccp(G_getW(cardBgSp)/2, G_getH(cardBgSp)/2), picNum2, showPicName2, {blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5), delay = 0.1, scale = 2, childNum=50})
                    end
                end

                if actionFlag == true then
                    cardBgSp:stopAllActions()

                    local time = self:getCardActionDelayTime(cardIdx)
                    local delayTime1 = CCDelayTime:create(time+0.03)
                    local acScale1 = CCScaleTo:create(showPicName2~=nil and 0.8 or 0.5, 0, 1)
                    local acScale2 = CCScaleTo:create(0.1, 1, 1)
                    local acFunc = CCCallFunc:create(showFunc)
                    local seq = G_getActionSequence({delayTime1,acScale1,acFunc,acScale2})
                    cardBgSp:runAction(seq)

                    local actionSp = G_addSp(cardBgSp:getParent(), ccp(cardBgSp:getPositionX(),cardBgSp:getPositionY()), showPicName.."1.png", {scale=2, opacity=0, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
                    G_setBlendFunc(actionSp, GL_SRC_ALPHA, GL_ONE)
                    local delayTime2 = CCDelayTime:create(time)
                    local fade1 = CCFadeIn:create(0.03)
                    local animate = G_getImageSequenceAnimate(showPicName,1,picNum,0.1,false)
                    local fade2 = CCFadeOut:create(0.03)
                    local function removeHandler( ... )
                        if actionSp and G_isNull(actionSp) == false then
                            actionSp:removeFromParentAndCleanup(true)
                            actionSp = nil
                        end
                    end
                    local endFunc = CCCallFunc:create(removeHandler)
                    local seq = G_getActionSequence({delayTime2, fade1, animate, fade2, endFunc})
                    actionSp:runAction(seq)
                else
                    showFunc()
                end
            end
        end
    end
end

-- 判断前一张牌是不是大奖，如果是，增加当前牌动画的延迟时间
function acXygjTeamDialog:getCardActionTime(cardIdx)
    local bRet = 0.5
    local userIdx = acXygjVoApi:getCardUserIdx(cardIdx)
    if userIdx then
        local reward, poolKey = acXygjVoApi:getCardRewardByUserIdx(userIdx, cardIdx)
        if acXygjVoApi:checkIsBigReward(poolKey) == true then
            bRet = 1.5
        end
    end
    return bRet
end

function acXygjTeamDialog:getCardActionDelayTime(cardIdx)
    local bRet = 0
    if cardIdx > 1 then
        for idx = 1, cardIdx-1, 1 do
            if self.cardDelayTime[idx] == nil then
                self.cardDelayTime[idx] = self:getCardActionTime(idx)
            end
            bRet = bRet + self.cardDelayTime[idx]
        end
    end
    return bRet
end

function acXygjTeamDialog:selectCardHandler(cardIdx)
    if acXygjVoApi:getTeamStatus() ~= 3 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acXygj_joinTeamPrompt6"),28)
        do return end
    end
    if acXygjVoApi:checkCanSelectCard() == false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acXygj_joinTeamPrompt7"),28)
        do return end
    end
    if acXygjVoApi:getCardUserIdx(cardIdx) ~= nil then
        G_showTipsDialog(getlocal("acXygj_selectRewardPrompt3"), 28)
        do return end
    end
    local function requestCallBack(needList)
        if needList then
            for k,v in pairs(needList) do
                self:refreshCard(v)
            end
        else
            self:refreshCard(cardIdx)
        end
    end
    acXygjVoApi:requestSelectCard(requestCallBack,cardIdx)
end

function acXygjTeamDialog:eventRefreshHandler(data)
    if data then
        if data.oType == 1 then
            base:setWait()
            if data.userList then
                for k, v in pairs(data.userList) do
                    self:refreshUserByIdx(v)
                end
            end
            if data.cardList then
                for k, v in pairs(data.cardList) do
                    self:refreshCard(v)
                end
            end
            base:cancleWait()
        end
    end
end

-- 请求超时会调用此方法
function acXygjTeamDialog:timeOutCallBack()
    self.pauseRefresh = nil
end

function acXygjTeamDialog:checkChangeToCard()
    -- 状态变化，刷新游戏状态
    if self.teamStatus ~= acXygjVoApi:getTeamStatus() then
        self.teamStatus = acXygjVoApi:getTeamStatus()
        if self.teamStatus == 3 then -- 游戏开始
            base:setWait()
            self:showCardContent()
            base:cancleWait()
        elseif self.teamStatus == 4 then -- 开奖结束 显示奖励
            self:refreshAllCard(true)
        end
    end
end

function acXygjTeamDialog:requestRefreshData()
    if self.pauseRefresh == true then
        do return end
    end
    self.pauseRefresh = true
    -- 请求超时监测
    base:addTimeOutEvent(self)
    local function requestCallBack(data)
        -- 取消监测
        base:removeTimeOutEvent(self)

        -- 先刷新玩家
        if data then
            local needRefreshUserList = acXygjVoApi:getNeedRefreshUserList(data.teamData)
            print("需要刷新的玩家数量：",#needRefreshUserList)
            G_dayin(needRefreshUserList)
            -- 同步数据
            acXygjVoApi:updateSpecialData(data)
            self:eventRefreshHandler({oType=1, userList=needRefreshUserList})
        end

        self:checkChangeToCard()

        self.pauseRefresh = nil
    end
    acXygjVoApi:requestInit(requestCallBack, true)
end

function acXygjTeamDialog:tick()
    
    if self:checkCanRefresh() == false then
        do return end
    end

    if acXygjVoApi:isEnd() then
        G_showSureSD(getlocal("acOver"), self.layerNum+1)
        self:close()
        do return end
    end

    -- 防止重复请求
    if self.pauseRefresh == true then
        do return end
    end

    if self.teamStatus == 2 and acXygjVoApi:getTeamStatus() == 3 then
        self:requestRefreshData()
        do return end
    end

    if self.teamStatus == 3 and acXygjVoApi:getTeamStatus() == 4 then
        self:requestRefreshData()
        do return end
    end

    if self.timeLb and tolua.cast(self.timeLb, "CCLabelTTF") then
        self.timeLb:setString(acXygjVoApi:getTeamStatusStr())
    end

    local status, leftTime = acXygjVoApi:getTeamStatus()
    if status == 1 and acXygjVoApi:checkNeedRefreshTeam() == true then
        acXygjVoApi:setLastTeamSyncTime()
        self:requestRefreshData()
        do return end
    end

    if self.cardRefreshFlag ~= true and status == 3 and leftTime ~= nil and leftTime > 2 and acXygjVoApi:checkNeedRefreshTeam() == true then
        self.cardRefreshFlag = true
        acXygjVoApi:setLastTeamSyncTime()
        self:requestRefreshData()
        do return end
    end
end





