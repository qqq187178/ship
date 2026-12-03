-- 活动 汤圆抽奖 第一页 抽奖
acTycjDialogTab1={}
function acTycjDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.tyItemList = {}
    nc.bagItemList = {}
    nc.eatNumTb = {0, 0} -- 第一位代表汤圆已经吃完的数量，第二位代表饼干吃完的数量
    nc.actionIdList = {}

    nc.showActionSwitch = nil -- 本地开关控制显示抽奖动画 2=显示 1=不显示
    nc.switchBtn = nil

    G_ap("public/acTycj/acTycjImage2")
    G_ap("public/acTycj/acTycjV2_eff")
    
	return nc
end

function acTycjDialogTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

    self.verStr = ""
    local vo=acTycjVoApi:getAcVo()
    if vo and vo.appear >= 2 then
        self.verStr = "_v"..vo.appear
    end
    self.appear = vo.appear
	self:initContent()
	return self.bgLayer
end

function acTycjDialogTab1:initContent()

    self.contentBg = CCLayer:create()
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 1)

    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0)})

    local vo=acTycjVoApi:getAcVo()

    local bgPic = "public/acTycj/acTycj_mainBg.jpg"
    if G_SH <= 960 then
        bgPic = "public/acTycj/acTycj_mainBg960.jpg"
    end
    local infoKey = "acTycj"..self.verStr.."_info"
    local btnStr1, btnStr2 = getlocal("acTycj"..self.verStr.."_lotteryBtn1"), getlocal("acTycj"..self.verStr.."_lotteryBtn2")

    if vo and vo.appear >= 2 then
        bgPic = "public/acTycj/acTycj_mainBg"..self.verStr..".jpg"
    end

    -- 背景
    local bkgSp=G_addSp_noPlist(self.contentBg, bgPic, ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})

    -- 时间
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.contentBg, ccp(G_SW/2, G_SH-178), getlocal("activity_timeLabel"), 18, {anchorCcp=ccp(0.5, 0), fColor=G_subTitleColor})
    G_addLb(self.contentBg,ccp(G_SW*0.5,G_SH-180),timeStr,18,{anchorCcp=ccp(0.5, 1)})

    -- i
    local paramTb={}
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-180), 7, infoKey,{anchorCcp=ccp(0.5,0.5), paramTb=paramTb})

    self:addSwitchBtn()
    
    local function addCostPropHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.parent and self.parent:checkCanRefresh() == true then
            self.parent:tabClick(1)
        end
    end

    local costPropItem = acTycjVoApi:getLotteryProp()
    local costItemSp = G_addItem(self.contentBg, self.layerNum, ccp(20,G_SH-182), 55, costPropItem, {isHideInfoPanelNum=true, isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5),childNum=3})
    self.costPropNumLb = G_addLb(self.contentBg, ccp(G_getPx(costItemSp)+95,G_getPy(costItemSp)), acTycjVoApi:getLotteryPropNum(), G_t5, {anchorCcp=ccp(0.5,0.5), childNum=3})
    local addItem, btnMenu = G_addBtn(self.contentBg, self.layerNum, ccp(0,0), nil, "newUI_plusBtn.png", "newUI_plusBtn.png", addCostPropHandler, {touchNum=6, childNum=3})
    addItem:setPosition(G_getPx(costItemSp)+140,G_getPy(costItemSp))
    G_addScale9Sp(self.contentBg, ccp(55,G_getPy(costItemSp)), "BlackBg.png", CCRect(2,2,1,1), CCSizeMake(125,25), {anchorCcp=ccp(0,0.5), childNum=1, opacity=125})

    local function redBagHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function requestCallBack(targetId,targetType,getRwd,oldStatusList,oldStatusList1)
            self:lotteryCallBack(targetType, targetId, getRwd, oldStatusList,oldStatusList1)
        end
        acTycjVoApi:requestLottery(requestCallBack,1,self.layerNum+1)
    end
    local normalItem = GetButtonItem6("newUI_btn8.png",redBagHandler,btnStr1,G_getLS(22,18))
    normalItem:setPosition(G_SW/4, 50)

    local function tyHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function requestCallBack(targetId,targetType,getRwd,oldStatusList)
            self:lotteryCallBack(targetType, targetId, getRwd, oldStatusList)
        end
        acTycjVoApi:requestLottery(requestCallBack,2,self.layerNum+1)
    end
    local highItem = GetButtonItem6("newUI_btn7.png",tyHandler,btnStr2,G_getLS(22,18))
    highItem:setPosition(G_SW/4*3, G_getPy(normalItem))

    btnMenu:addChild(normalItem)
    btnMenu:addChild(highItem)

    local function addCostProp(parent,num)
        local costItemSp = G_addItem(parent, self.layerNum, ccp(G_getW(parent)/2-5,G_getH(parent)+20), 40, costPropItem, {isNoBg=true,isShowNum=false,anchorCcp=ccp(1,0.5)})
        local costPropNumLb = G_addLb(parent, ccp(G_getW(parent)/2,G_getPy(costItemSp)), num, G_t5, {anchorCcp=ccp(0,0.5), childNum=3})
        return costPropNumLb, costItemSp
    end
    self.costNumLb1 = addCostProp(normalItem,acTycjVoApi:getLotteryCostNum(1))
    self.costNumLb2 = addCostProp(highItem,acTycjVoApi:getLotteryCostNum(2))

    self:initTangYuanAndHongBao()

end

-- 初始化汤圆和红包
function acTycjDialogTab1:initTangYuanAndHongBao()

    local function clickTangYuan(p1,p2,tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        print("tag == ",tag)
        self:clickTangYuanHandler(tag - 10000)
    end

    for tyId = 1, acTycjVoApi:getCfg("tyNums"), 1 do
        local tyBgSp = G_addSp(self.contentBg, acTycjVoApi:getTyPos(tyId), acTycjVoApi:getTangYuanPic(tyId), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        local touchSpPos = getCenterPoint(tyBgSp)
        if acTycjVoApi:getTangYuanType(tyId) == 1 then
            if self.appear == 2 then
                local picId = acTycjVoApi:getTyPicId(tyId)
                if picId == 1 then
                    touchSpPos = ccp(G_getW(tyBgSp)/2, 190)
                elseif picId == 2 then
                    touchSpPos = ccp(G_getW(tyBgSp)/2, 130)
                elseif picId == 3 then
                    touchSpPos = ccp(G_getW(tyBgSp)/2, 75)
                end
            end
            G_addScale9Sp(tyBgSp, touchSpPos, "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(80, 80), {anchorCcp=ccp(0.5,0.5), opacity=0, layerNum=self.layerNum, touchNum=5, callFun=clickTangYuan, tag=10000+tyId} )
        end
        self.tyItemList[tyId] = tyBgSp

        self:addTangYuanRwdItem(tyBgSp,tyId)
    end

    for rbId = 1, acTycjVoApi:getCfg("hbNums"), 1 do
        local rbBgSp = G_addSp(self.contentBg, acTycjVoApi:getRbPos(rbId), "acTycj"..self.verStr.."_rb"..acTycjVoApi:getRedBagStatus(rbId)..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        if self.appear == 2 then
            if rbId == 2 or rbId == 7 then
                rbBgSp:setScale(0.9)
            end
        else
            rbBgSp:setRotation(math.random(-100,100))
        end
        self.bagItemList[rbId] = rbBgSp
        local itemSp = G_addItem(rbBgSp, self.layerNum, getCenterPoint(rbBgSp), G_getH(rbBgSp), acTycjVoApi:getRbItem(), {isHideInfoPanelNum=true,touchNum=6,isShowNum=false, childNum=1, isNoBg=true, anchorCcp=ccp(0.5,0.5)})
        itemSp:setVisible(false)
        if acTycjVoApi:getRedBagStatus(tyId) == 2 then
            self:addEatNum(1)
        end
    end

    -- 特殊处理 虚拟饼干 用于展示勺子效果
    local specialSp = G_addSp(self.contentBg, acTycjVoApi:getRbPos(9), "acTycj"..self.verStr.."_special.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    self.bagItemList[9] = specialSp
    local arrowSp = G_addSp(specialSp, ccp(40,75), "acTycj_arrow.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    local fade1 = CCFadeTo:create(0.3, 125)
    local fade2 = CCFadeTo:create(0.3, 255)
    local move1 = CCMoveTo:create(0.3, ccp(G_getPx(arrowSp), G_getPy(arrowSp)+10))
    local move2 = CCMoveTo:create(0.3, ccp(G_getPx(arrowSp), G_getPy(arrowSp)))
    local seq1 = CCSequence:createWithTwoActions(fade1, fade2)
    local seq2 = CCSequence:createWithTwoActions(move1, move2)
    local spawn = CCSpawn:createWithTwoActions(seq1, seq2)
    arrowSp:runAction(CCRepeatForever:create(spawn))
end

function acTycjDialogTab1:addTangYuanRwdItem(parent,tyId)
    local rwdItem
    if acTycjVoApi:getTangYuanType(tyId) == 1 then -- 自选奖励 特殊汤圆
        rwdItem = acTycjVoApi:getSelectRewardByTyId(tyId)
    else
        rwdItem = acTycjVoApi:getTyNormalRewardByTyId(tyId)
    end
    local iconPos = getCenterPoint(parent)
    local picId = acTycjVoApi:getTyPicId(tyId)
    if self.appear and self.appear == 2 then
        if picId == 1 then
            iconPos = ccp(G_getW(parent)/2, 190)
        elseif picId == 2 then
            iconPos = ccp(G_getW(parent)/2, 130)
        elseif picId == 3 then
            iconPos = ccp(G_getW(parent)/2, 75)
        end
    end
    local vo=acTycjVoApi:getAcVo()
    if rwdItem then
        local iconBg = G_addSp(parent, iconPos, acTycjVoApi:getTangYuanBg(tyId), {noTouch=noTouch, anchorCcp=ccp(0.5,0.5), childNum=1, tag=32})
        local iconWidth = 50
        if vo and vo.appear >= 2 then
            iconWidth = 45
        end
                
        local itemSp, iconScale = G_getItemIcon(rwdItem, iconWidth, true, self.layerNum)
        itemSp:setTouchPriority(-(self.layerNum-1)*20-3)
        itemSp:setAnchorPoint(ccp(0.5, 0.5))
        itemSp:setPosition(iconPos)
        parent:addChild(itemSp, 3)
        itemSp:setTag(33)

        local numLbPos = ccp(70+50+20,-30)
        local lbColor = G_ColorBlack
        local lbAnc = ccp(1,0)
        if vo and vo.appear >= 2 then
            local lbBg = G_addSp(itemSp, ccp(itemSp:getContentSize().width/2, -25), "acTycj_numBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
            lbBg:setScale(1/iconScale)
            numLbPos = ccp(G_getPx(lbBg), G_getPy(lbBg))
            lbColor = G_ColorWhite
            lbAnc = ccp(0.5, 0.5)
        end

        local numLb=GetTTFLabel("x"..FormatNumber(rwdItem.num),20/iconScale)
        numLb:setAnchorPoint(lbAnc)
        numLb:setPosition(numLbPos)
        numLb:setColor(lbColor)
        itemSp:addChild(numLb, 3)

        if acTycjVoApi:getTangYuanType(tyId) == 1 then
            G_addSp(parent, ccp(G_getPx(iconBg)+G_getW(iconBg)/4,G_getPy(iconBg)+G_getH(iconBg)/4), "newUI_replaceFlag.png", {scale=1.1,noTouch=noTouch, anchorCcp=ccp(0.5,0.5), childNum=4, tag=34})
        end
        if acTycjVoApi:getTangYuanStatus(tyId) == 2 then
            self:addEatNum(2)
            itemSp:setColor(ccc3(120,120,120))
        end
    else
        if acTycjVoApi:getTangYuanType(tyId) == 1 then
            G_addSp(parent, iconPos, "acTycj"..self.verStr.."_tySelect1.png", {noTouch=noTouch, anchorCcp=ccp(0.5,0.5), childNum=1, tag=31})
        end
    end
end

function acTycjDialogTab1:refreshTangYuan(tyId)
    if self.parent:checkCanRefresh() == false then
        do return end
    end
    if G_isNull(self.contentBg) == true then
        do return end
    end
    if self.tyItemList[tyId] then

        local tyPic = acTycjVoApi:getTangYuanPic(tyId)
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(tyPic)
        self.tyItemList[tyId]:setDisplayFrame(frame)

        for tag = 31, 34, 1 do
            local target = self.tyItemList[tyId]:getChildByTag(tag)
            if target ~= nil then
                target:removeFromParentAndCleanup(true)
                target = nil
            end
        end
        self:addTangYuanRwdItem(self.tyItemList[tyId],tyId)
    end
end

function acTycjDialogTab1:clickTangYuanHandler(tyId)
    if acTycjVoApi:getTangYuanType(tyId) == 1 then
        local function selectRewardCallBack()
            self:refreshTangYuan(tyId)
        end
        acTycjVoApi:showSelectRewardSD(self.layerNum+1,tyId,selectRewardCallBack)
    end
end

function acTycjDialogTab1:refreshRedBag(rbId)
    if self.parent:checkCanRefresh() == false then
        do return end
    end
    if G_isNull(self.contentBg) == true then
        do return end
    end

    if rbId > acTycjVoApi:getCfg("hbNums") then
        do return end
    end

    if self.bagItemList[rbId] then
        if acTycjVoApi:getRedBagStatus(tyId) == 2 then
            self:addEatNum(1)
        end
        local rbPic = "acTycj"..self.verStr.."_rb"..acTycjVoApi:getRedBagStatus(rbId)..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(rbPic)
        self.bagItemList[rbId]:setDisplayFrame(frame)
    end
end

function acTycjDialogTab1:resetEatNum(lotteryType)
    if lotteryType then
        self.eatNumTb[lotteryType] = 0
    else
        self.eatNumTb = {0, 0}
    end
end

function acTycjDialogTab1:addEatNum(lotteryType)
    self.eatNumTb[lotteryType] = self.eatNumTb[lotteryType] + 1
end

function acTycjDialogTab1:refreshAllTarget(targetType)
    if targetType == 1 then
        for rbId, v in pairs(self.bagItemList) do
            self:refreshRedBag(rbId)
        end
    elseif targetType == 2 then
        for tyId, v in pairs(self.tyItemList) do
            self:refreshTangYuan(tyId)
        end
    end
end

function acTycjDialogTab1:lotteryRefreshHandler(targetId,targetType)
    if self.parent:checkCanRefresh() == false then
        do return end
    end
    if G_isNull(self.contentBg) == true then
        do return end
    end
    if targetType == 2 then -- 抽中汤圆 需要刷新饼干
        self:resetEatNum(1)
        self:refreshAllTarget(1)
    end
    if acTycjVoApi:getTargetEatNum(targetType) < self.eatNumTb[targetType] then
        self:resetEatNum()
        self:refreshAllTarget(targetType)
        do return end
    end
    if targetType == 1 then
        self:refreshRedBag(targetId)
    elseif targetType == 2 then
        self:refreshTangYuan(targetId)
    end
end

function acTycjDialogTab1:refreshLotteryCostNum()
    if self.parent:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.contentBg) == true then
        do return end
    end

    if self.costPropNumLb and G_isNull(self.costPropNumLb) == false then
        self.costPropNumLb:setString(acTycjVoApi:getLotteryPropNum())
    end

    for lotteryType = 1, 2, 1 do
        local lb = self["costNumLb"..lotteryType]
        if lb and G_isNull(lb) == false then
            lb:setString(acTycjVoApi:getLotteryCostNum(lotteryType))
        end
    end
end

-- 汤圆抽奖特效
function acTycjDialogTab1:showActionHandler(lotteryType, targetId, callBack, oldStatusList, oldStatusList1)
    if self.parent:checkCanRefresh() == false then
        do return end
    end
    if G_isNull(self.contentBg) == true then
        do return end
    end

    if self.showActionSwitch == 2 then
        local function endCallBack()
            self.actionIdList = acTycjVoApi:getActionIdList(lotteryType, targetId, oldStatusList)
            -- self:showEffect(lotteryType, 1, callBack)

            if self.appear and self.appear == 2 then
                self:showEffectV2(lotteryType, 1, callBack)
            else
                self:showEffect(lotteryType, 1, callBack)
            end
        end
        if lotteryType == 2 and oldStatusList1 then -- 汤圆抽奖  需要在汤圆动画之前先展示饼干的动画
            self.actionIdList = acTycjVoApi:getActionIdList(1, 9, oldStatusList1)
            -- self:showEffect(1, 1, endCallBack)

            if self.appear and self.appear == 2 then
                self:showEffectV2(1, 1, endCallBack)
            else
                self:showEffect(1, 1, endCallBack)
            end
        else
            endCallBack()
        end
    else
        self.actionIdList = {targetId}
        -- self:showEffect(lotteryType, 1, callBack)

        if self.appear and self.appear == 2 then
            self:showEffectV2(lotteryType, 1, callBack)
        else
            self:showEffect(lotteryType, 1, callBack)
        end
    end
end

-- 第二版抽奖特效 1 爆竹 2 孔明灯
function acTycjDialogTab1:showEffectV2(lotteryType, idx, callBack)
    -- 选中的爆竹或者孔明得灯
    local spList = lotteryType == 1 and self.bagItemList or self.tyItemList
    local curId = self.actionIdList[idx]
    local nextId = self.actionIdList[idx + 1]
    local isEnd = nextId == nil and 1 or 0 -- 最后一个了，为中奖的目标id
    local actionSpStr = "acTycj_v2_select_"
    local actionPicNum = 7
    if lotteryType == 1 and curId == 9 then
        actionSpStr = "acTycj_effect2_3_"
        actionPicNum = 8
    end

    local parentSp = spList[curId]
    if parentSp then
        local function actionEndHandler()
            self.contentBg:reorderChild(parentSp, 1)
            if isEnd > 0 then
                if callBack then
                    callBack()
                end
            else
                self:showEffectV2(lotteryType, idx + 1, callBack)
            end
        end

        local tyPic
        local effPic
        if lotteryType == 2 then
            tyPic = acTycjVoApi:getTangYuanPic(curId)
        end

        local spScale = 1
        local acPos = getCenterPoint(parentSp)
        if lotteryType == 1 then
            spScale = 0.6
        elseif lotteryType == 2 then 
            if tyPic == "acTycj_v2_ty1_1.png" or tyPic == "acTycj_v2_ty1_2.png" then
                effPic = "acTycj_v2_ty1_1.png"
                spScale = 1
                acPos = ccp(G_getW(parentSp)/2, G_getH(parentSp)-75)
            elseif tyPic == "acTycj_v2_ty2_1.png" or tyPic == "acTycj_v2_ty2_2.png" then
                effPic = "acTycj_v2_ty2_1.png"
                spScale = 1
                acPos = ccp(G_getW(parentSp)/2, G_getH(parentSp)-75)
            elseif tyPic == "acTycj_v2_ty3_1.png" or tyPic == "acTycj_v2_ty3_2.png" then
                effPic = "acTycj_v2_ty3_1.png"
                spScale = 0.8
            end
        end

        if isEnd > 0 then
            local effSpTag = 100
            local actionSp = tolua.cast(parentSp:getChildByTag(effSpTag), "CCSprite")
            if actionSp == nil then
                actionSp = G_addOneEff(parentSp, acPos, actionPicNum, actionSpStr, {scale=spScale, anchorCcp=ccp(0.5, 0.5), childNum = 99, delay = 0.1, blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=1, tag=effSpTag, isOne=true})
                actionSp:setOpacity(0)
            end
            -- 光圈闪烁
            local fade1 = CCFadeIn:create(0.15)
            local fade2 = CCFadeOut:create(0.15)
            local fade3 = CCFadeIn:create(0.15)
            local fade4 = CCFadeOut:create(0.25)
            if actionSp then
                actionSp:runAction(G_getActionSequence({fade1, fade2, fade3, fade4}))
            end

            if lotteryType == 1 then
                if curId == 9 then
                    G_addOneEff(parentSp, ccp(G_getW(parentSp)/2, G_getH(parentSp)/2), 7, "acTycj_effect1_2_", {anchorCcp=ccp(0.5, 0.5), childNum = 99, delay = 0.1, blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=1, isOne=true, callBack=actionEndHandler})
                else
                    -- 烟花爆炸
                    local function showBoom()
                        G_addOneEff(parentSp, ccp(G_getW(parentSp)/2, 70), 12, "acTycj_v2_fireBoom_", {anchorCcp=ccp(0.5, 0), childNum = 99, delay = 0.1, blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=0, isOne=true, callBack=actionEndHandler})
                    end
                    -- 烟花点燃
                    G_addOneEff(parentSp, ccp(G_getW(parentSp)/2, 20), 7, "acTycj_v2_fire_", {anchorCcp=ccp(0.5, 0), childNum = 99, delay = 0.1, blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=0, isOne=true, callBack=showBoom})
                end
            elseif lotteryType == 2 then
                local effSp = tolua.cast(parentSp:getChildByTag(1000), "CCSprite")
                if effSp then
                    effSp:setAnchorPoint(ccp(0.5,0.5))
                    effSp:setPosition(getCenterPoint(parentSp))
                    effSp:setOpacity(255)
                    effSp:setScale(1)
                else
                    effSp = CCSprite:createWithSpriteFrameName(effPic)
                    effSp:setAnchorPoint(ccp(0.5,0.5))
                    effSp:setPosition(getCenterPoint(parentSp))
                    effSp:setTag(1000)
                    parentSp:addChild(effSp, 100)
                end

                local scaleTo = CCScaleTo:create(1, 0.5)
                local moveTo = CCMoveTo:create(1, ccp(G_getW(parentSp)/2+50, G_getH(parentSp)/2+260))
                local fadeTo = CCFadeOut:create(1)
                local spawn = G_getActionSpawn({scaleTo, moveTo, fadeTo})
                local function moveEnd()
                    actionEndHandler()
                    if effSp then
                        effSp:removeFromParentAndCleanup(true)
                    end
                end
                effSp:runAction(G_getActionSequence({spawn, CCCallFunc:create(moveEnd)}))
            end
        else
            local effSpTag = 101
            local actionSp = tolua.cast(parentSp:getChildByTag(effSpTag), "CCSprite")
            if actionSp == nil then
                actionSp = G_addOneEff(parentSp, acPos, actionPicNum, actionSpStr, {scale=spScale, anchorCcp=ccp(0.5, 0.5), childNum = 99, delay = 0.1, blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=1, tag=effSpTag, isOne=true, callBack=actionEndHandler})
                actionSp:setOpacity(0)
            end
            local fade1 = CCFadeIn:create(0.35)
            local fade2 = CCFadeOut:create(0.35)
            if actionSp then
                actionSp:runAction(G_getActionSequence({fade1, fade2}))
            end                
        end
    end
end

function acTycjDialogTab1:showEffect(lotteryType, idx, callBack)
    local spList = lotteryType == 1 and self.bagItemList or self.tyItemList
    local curId = self.actionIdList[idx]
    local nextId = self.actionIdList[idx + 1]
    local isEnd = nextId == nil and 1 or 0 -- 最后一个了，为中奖的目标id
    if isEnd == 1 and lotteryType == 1 and curId == 9 then
        isEnd = 2
    end
    local parentSp = spList[curId]
    if parentSp then
        -- 特效类型 1=跳一下 2=中奖
        local actionType = isEnd == 1 and 2 or 1

        local actionSp = tolua.cast(parentSp:getChildByTag(50 + actionType), "CCSprite")
        if actionSp == nil then
            actionSp = self:addActionSp(parentSp, actionType, lotteryType, curId)
        end
        local nextSp = spList[nextId]
        local isShowArrow = false
        -- 如果是流星特效，需要旋转角度
        if isEnd == 0 and lotteryType == 2 and actionType == 1 and nextSp then
            isShowArrow = true
        end
        if isShowArrow == true then
            actionSp:setAnchorPoint(ccp(0.1,0.5))
            local stPos = ccp(G_getPx(parentSp), G_getPy(parentSp))
            local endPos = ccp(G_getPx(nextSp), G_getPy(nextSp))
            local rotation = getR(stPos, endPos)
            actionSp:setRotation(rotation-90)
            local distance = G_getDistance(stPos.x,stPos.y,endPos.x,endPos.y)
            actionSp:setScaleX((distance+20)/G_getW(actionSp))
            self.contentBg:reorderChild(parentSp, 99)
        end

        local frameTime = 0.1
        if actionType == 1 then
            frameTime = 0.07
        end
        local picName, picNum = self:getEffectPicName(actionType, lotteryType, curId)
        local targetAction = G_getImageSequenceAnimate(picName, 1, picNum, frameTime)
        local fade1 = CCFadeIn:create(0)
        local fade2 = CCFadeOut:create(0)
        local spaceTimeDelay = CCDelayTime:create(0)
        local function actionEndHandler()
            self.contentBg:reorderChild(parentSp, 1)
            if isEnd > 0 then
                if callBack then
                    callBack()
                end
            else
                self:showEffect(lotteryType, idx + 1, callBack)
            end
        end
        local endFunc = CCCallFunc:create(actionEndHandler)
        local seq = G_getActionSequence({ fade1, targetAction, fade2, spaceTimeDelay, endFunc })
        actionSp:runAction(seq)
    end
end

function acTycjDialogTab1:addActionSp(parent, actionType, lotteryType, targetId)
    local sp = G_addSp(parent, getCenterPoint(parent), self:getEffectPicName(actionType, lotteryType, targetId).."1.png", {tag=(50+actionType), noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=99})
    sp:setOpacity(0)
    if lotteryType == 2 then
        if acTycjVoApi:getTangYuanType(targetId) == 2 then
            sp:setScale(0.77)
        end
    end
    G_setBlendFunc(sp, GL_SRC_ALPHA, GL_ONE)
    return sp
end

function acTycjDialogTab1:getEffectPicName(actionType, lotteryType, targetId)
    local picId = actionType
    local picNum = lotteryType == 1 and (9-actionType) or 8
    if lotteryType == 2 and picId == 2 then
        picId = acTycjVoApi:getTangYuanType(targetId) + 1
    end
    return "acTycj_effect"..lotteryType.."_"..picId.."_", picNum
end

function acTycjDialogTab1:lotteryCallBack(targetType, targetId, getRwd, oldStatusList,oldStatusList1)
    local function actionCallBack()
        if getRwd then
            FormatItem2(getRwd,true,true)
        end
        self:lotteryRefreshHandler(targetId,targetType)
        self:refreshLotteryCostNum()
        self:removeForbidTouch()
    end
    self:forbidTouch()
    self:showActionHandler(targetType, targetId, actionCallBack, oldStatusList,oldStatusList1)
end

function acTycjDialogTab1:tick()
    if self.parent:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.contentBg) == true then
        do return end
    end

    self:refreshLotteryCostNum()
end

function acTycjDialogTab1:forbidTouch()
    if self.parent:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.contentBg) == true then
        do return end
    end

    G_addScale9Sp(self.contentBg, ccp(0, 0), "BlackBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {layerNum=self.layerNum, touchNum=99, opacity=0, tag=999, anchorCcp=ccp(0, 0)})
end

function acTycjDialogTab1:removeForbidTouch()
    if self.parent:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.contentBg) == true then
        do return end
    end
    local sp = self.contentBg:getChildByTag(999)
    if sp then
        sp:removeFromParentAndCleanup(true)
    end
end

function acTycjDialogTab1:addSwitchBtn()

    if self.switchBtn ~= nil then
        do return end
    end

    local switchLb = G_addWrapLb(self.contentBg, ccp(0, 0), "", G_getLS(20,16), 150, {anchorCcp=ccp(0.5, 1),lbType="center"})

    local localKey = "acTycj_actionSwitch@"..base.curZoneID.."@"..playerVoApi:getUid()
    local function operateHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self.showActionSwitch = self.showActionSwitch % 2 + 1
        CCUserDefault:sharedUserDefault():setIntegerForKey(localKey, self.showActionSwitch)
        if self.switchBtn and G_isNull(self.switchBtn) == false then
            self.switchBtn:setSelectedIndex(self.showActionSwitch-1)
        end
    end

    local btnPic1, btnPic2 = "ui2022_setBtn2.png", "ui2022_setBtn1.png"
    local switchSp1 = CCSprite:createWithSpriteFrameName(btnPic1)
    local switchSp2 = CCSprite:createWithSpriteFrameName(btnPic1)
    local menuItemSp1 = CCMenuItemSprite:create(switchSp1,switchSp2)
    local switchSp3 = CCSprite:createWithSpriteFrameName(btnPic2)
    local switchSp4 = CCSprite:createWithSpriteFrameName(btnPic2)
    local menuItemSp2 = CCMenuItemSprite:create(switchSp3,switchSp4)
    local switchItem = CCMenuItemToggle:create(menuItemSp1)
    switchItem:addSubItem(menuItemSp2)
    switchItem:setAnchorPoint(CCPointMake(1,0.5))
    switchItem:setPosition(G_SW-30,G_SH-230)
    switchItem:registerScriptTapHandler(operateHandler)
    switchItem:setSelectedIndex(0)
    switchItem:setScale(0.8)
    switchLb:setPosition(G_getPx(switchItem)-G_getW(switchItem)/2+5, G_getPy(switchItem)-G_getH(switchItem)/2)
        
    if self.showActionSwitch == nil then
        local flag = tonumber(CCUserDefault:sharedUserDefault():getIntegerForKey(localKey))
        -- 本地数据存在，则取值
        if flag and flag > 0 and flag < 3 then
            self.showActionSwitch = flag
        else
            self.showActionSwitch = 2
        end
    end
    switchItem:setSelectedIndex(self.showActionSwitch-1)
    switchLb:setString(getlocal("acTycj_showActionSwitch"))
    
    local menuBtn = CCMenu:createWithItem(switchItem)
    menuBtn:setPosition(0,0)
    menuBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(menuBtn)
    self.switchBtn = switchItem

end

function acTycjDialogTab1:dispose()

	if self.bgLayer and G_isNull(self.bgLayer) == false then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil

    G_rp("public/acTycj/acTycjImage2")
    G_rp("public/acTycj/acTycjV2_eff")
    G_rj("public/ac_newBkg.jpg")
end
