-- 携友共进 活动首页
acXygjDialog=commonDialog:new()

function acXygjDialog:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acXygj/acXygjImage")
    G_ap("public/acXygj/acXygjImage2")
    return nc
end

function acXygjDialog:dispose()
    base:removeFromNeedRefresh(self)
    self = nil
    G_rp("public/acXygj/acXygjImage")
    G_rp("public/acXygj/acXygjImage2")
end

function acXygjDialog:initTableView()

    self.panelLineBg:setVisible(false)

    self:initContent()

    base:addNeedRefresh(self)
end

function acXygjDialog:initContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    G_addSp_noPlist(self.bgLayer, "public/acXygj/acXygj_mainBg.jpg", ccp(G_SW/2, G_SH-75), {anchorCcp=ccp(0.5, 1), childNum=1})
    G_addOneEff(self.bgLayer, ccp(G_SW*0.5, G_SH-70), 10, "acXygj_mainEffect", {blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 1), delay = 0.1, scale = 2, childNum=1})

    self.contentBg = CCLayer:create()
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    local vo=acXygjVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.contentBg,ccp(G_SW*0.5,G_SH-120),timeStr,23,{anchorCcp=ccp(0.5,0.5)})

    local paramTb={nil, {acXygjVoApi:getJobLotteryNum(1),acXygjVoApi:getJobLotteryNum(2)}}
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-120), 5, "acXygj_info",{anchorCcp=ccp(0.5,0.5), paramTb=paramTb})

    local function addCostPropHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require("luascript/script/game/gamemodel/activity/acFhjtbVoApi")
        acFhjtbVoApi:showPropGetWaysSD(self.layerNum + 1, getlocal("tactical_getWay"), "xygj", acXygjVoApi:getCfg("getActive"))
    end

    local costPropItem = FormatItem(acXygjVoApi:getCfg("acProp"))[1]
    local costItemSp = G_addItem(self.contentBg, self.layerNum, ccp(20,G_SH-180), 55, costPropItem, {isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5),childNum=3})
    self.costPropNumLb = G_addLb(self.contentBg, ccp(G_getPx(costItemSp)+95,G_getPy(costItemSp)), acXygjVoApi:getTeamPropNum(), G_t5, {anchorCcp=ccp(0.5,0.5), childNum=3})
    local addItem, btnMenu = G_addBtn(self.contentBg, self.layerNum, ccp(0,0), nil, "newUI_plusBtn.png", "newUI_plusBtn.png", addCostPropHandler, {touchNum=6, childNum=3})
    addItem:setPosition(G_getPx(costItemSp)+140,G_getPy(costItemSp))

    G_addScale9Sp(self.contentBg, ccp(55,G_getPy(costItemSp)), "BlackBg.png", CCRect(2,2,1,1), CCSizeMake(125,25), {anchorCcp=ccp(0,0.5), childNum=1, opacity=125})

    local function recordHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acXygjVoApi:showdRecordSD(self.layerNum+1)
    end
    local recordItem = GetButtonItem6("adj_icon_record.png",recordHandler)
    recordItem:setPosition(G_SW-50, G_SH-185)

    local function displayRewardHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acXygjVoApi:showdRewardDisplaySD(self.layerNum+1)
    end
    local rewardItem = GetButtonItem6("adj_icon_rewardPreview.png",displayRewardHandler)
    rewardItem:setPosition(G_SW-50, G_SH-250)

    local function captainHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function joinCallBack()
            acXygjVoApi:showTeamDialog(self.layerNum+1)
            self:close()
            G_dadian2("acXygj_selectJob1",1)
        end
        acXygjVoApi:requestTeam(joinCallBack,1,self.layerNum+1)
    end
    local captainItem = GetButtonItem6("newUI_btn8.png",captainHandler,getlocal("acXygj_captainBtn"),G_getLS(22,18))
    captainItem:setPosition(G_SW/4, 50)

    local function partnerHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function joinCallBack()
            acXygjVoApi:showTeamDialog(self.layerNum+1)
            self:close()
            G_dadian2("acXygj_selectJob2",1)
        end
        acXygjVoApi:requestTeam(joinCallBack,2,self.layerNum+1)
    end
    local partnerItem = GetButtonItem6("newUI_btn7.png",partnerHandler,getlocal("acXygj_partnerBtn"),G_getLS(22,18))
    partnerItem:setPosition(G_SW/4*3, G_getPy(captainItem))

    btnMenu:addChild(recordItem)
    btnMenu:addChild(rewardItem)
    btnMenu:addChild(captainItem)
    btnMenu:addChild(partnerItem)

    local function addCostProp(parent,num)
        local costItemSp = G_addItem(parent, self.layerNum, ccp(G_getW(parent)/2-5,G_getH(parent)+20), 40, costPropItem, {isNoBg=true,isShowNum=false,anchorCcp=ccp(1,0.5)})
        local costPropNumLb = G_addLb(parent, ccp(G_getW(parent)/2,G_getPy(costItemSp)), num, G_t5, {anchorCcp=ccp(0,0.5), childNum=3})
        return costItemSp, costPropNumLb
    end
    addCostProp(captainItem,acXygjVoApi:getCfg("leaderNeed"))
    addCostProp(partnerItem,acXygjVoApi:getCfg("memberNeed"))

    self:refreshSelectReward()
end

function acXygjDialog:refreshSelectReward()
    for rwdIdx = 1, acXygjVoApi:getCfg("chooseNums"),1 do
        self:initSelectReward(rwdIdx)
    end
end

function acXygjDialog:initSelectReward(rwdIdx)

    if tolua.isnull(self.contentBg) == true then
        do return end
    end

    local startPosY = 210
    if G_isIphoneX() == true then
        startPosY = 300
    elseif G_isIphone5() == false then
        startPosY = 185
    end
    if self.selectRwdBg == nil then
        self.selectRwdBg = CCLayer:create()
        self.selectRwdBg:setAnchorPoint(ccp(0,0))
        self.selectRwdBg:setPosition(0,0)
        self.contentBg:addChild(self.selectRwdBg, 1)

        local rewardBgSp = G_addScale9Sp(self.selectRwdBg, ccp(G_SW*0.5,startPosY), "acXygj_contentBg.png", CCRect(0,35,613,1), CCSizeMake(613,250), {anchorCcp=ccp(0.5,0), childNum=1})
        
        G_addWrapLb(rewardBgSp, ccp(G_getW(rewardBgSp)/2, G_getH(rewardBgSp)-14), getlocal("acXygj_selectReward"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        G_addWrapLb(rewardBgSp, ccp(G_getW(rewardBgSp)/2, G_getH(rewardBgSp)-40), getlocal("acXygj_selectRewardDesc"), G_getLS(20,16), 560, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
        G_addWrapLb(rewardBgSp, ccp(G_getW(rewardBgSp)/2, -5), getlocal("acXygj_selectRewardDesc2"), G_getLS(20,16), G_SW-40, {anchorCcp=ccp(0.5,1), fColor=G_newGuideFontColor, childNum=1, lbType="center", lbTypeV="top"})
    end

    if tolua.isnull(self.selectRwdBg) == true then
        do return end
    end

    local chooseNum = acXygjVoApi:getCfg("chooseNums")
    local rewardPosXTb = G_getIconSequencePosx(2,135,G_SW/2,chooseNum)
    local rwdBgSp = tolua.cast(self.selectRwdBg:getChildByTag(100 + rwdIdx),"LuaCCSprite")
    if rwdBgSp ~= nil then
        rwdBgSp:removeAllChildrenWithCleanup(true)
    else
        local function selectRewardHandler()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function selectCallBack()
                base:setWait()
                self:refreshSelectReward()
                base:cancleWait()
            end
            acXygjVoApi:showdSelectRewardSD(self.layerNum+1,selectCallBack)
        end
        rwdBgSp = G_addSp(self.selectRwdBg, ccp(rewardPosXTb[rwdIdx],startPosY+85), "acXygj_rewardBg.png", {layerNum=self.layerNum, touchNum=6, callFun=selectRewardHandler, anchorCcp=ccp(0.5,0.5), childNum=1, tag=100+rwdIdx})
    end
    
    local selectIdx = acXygjVoApi:getSelectRewardIdx(rwdIdx)
    if selectIdx ~= nil then
        local rwdItem = acXygjVoApi:getBigRewardByIdx(selectIdx)
        local iconWidth = 100
        rwdBgSp:setOpacity(0)
        G_addItem(rwdBgSp, self.layerNum, getCenterPoint(rwdBgSp), iconWidth, rwdItem, {isShowNum=true, tag=33, anchorCcp=ccp(0.5,0.5)})
    end
end

function acXygjDialog:refreshCoinCurNum()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.costPropNumLb) == true then
        do return end
    end

    if self.costPropNumLb then
        self.costPropNumLb:setString(acXygjVoApi:getTeamPropNum())
    end

end

function acXygjDialog:tick()
    
    if self:checkCanRefresh() == false then
        do return end
    end

    self:refreshCoinCurNum()
end
