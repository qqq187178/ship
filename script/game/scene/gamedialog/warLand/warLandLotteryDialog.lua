
-- 战地孤岛 抽奖界面 
warLandLotteryDialog=commonDialog:new()

function warLandLotteryDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/warLand/warLandLotteryImage")
    return nc
end

function warLandLotteryDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/warLand/warLandLotteryImage")
    G_rj("public/warLand/warLand_bkg_1.jpg")
end

function warLandLotteryDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)

    G_addSp_noPlist(self.bgLayer, "public/warLand/warLand_bkg_1.jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    local paramTb = {nil,warLandVoApi:getCfg("drawNum"),{warLandVoApi:getCfg("drawCost")[1],warLandVoApi:getCfg("drawCost")[2],warLandVoApi:getCfg("drawCost")[3], warLandVoApi:getCfg("initCost")}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-120), 4, "warLand_lotteryInfo", {touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=5})

    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        elseif tag == 12 then
            warLandVoApi:showLogSD(self.layerNum+1,self)
        elseif tag == 13 then
            G_showLotteryPercentSD({layerNum=self.layerNum+1, parent=self.parent, propList=warLandVoApi:getLotteryPercentList()})
        end
    end

    local btnItem1, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), getlocal("activity_tjlb_title"), "tjlb_enterIcon.png","tjlb_enterIcon.png", clickBtnHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=11, anchorCcp=ccp(0.5,0.5), touchNum=8, childNum=8})
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(G_SW-60, G_is5x(200,40) + 150)

    -- 抽奖日志
    local btnItem3 = GetButtonItem6("adj_icon_record.png",clickBtnHandler,getlocal("warLand_lotteryLog"),G_getLS(20,16),37,100,1)
    btnItem3:setPosition(60, G_getPy(btnItem1))
    btnMenu:addChild(btnItem3)
    btnItem3:setTag(12)

    local btnItem4 = GetButtonItem6("newUI_btn24.png",clickBtnHandler,getlocal("lotteryPercent"),G_getLS(20,16),37,100,1)
    btnItem4:setPosition(60, G_getPy(btnItem3)+100)
    btnMenu:addChild(btnItem4)
    btnItem4:setTag(13)
end

function warLandLotteryDialog:initTableView()

    self:initEff()
    self:initBtn()
    
    -- 跳过动画
    local showSp1, showSp2
    local function jumpTouch()
        local temp = warLandVoApi:getJumpFlag()
        local setValue
        if temp == nil or temp == "" or tonumber(temp) == 0 then
            setValue = 1
            showSp1:setVisible(false)
            showSp2:setVisible(true)
        else
            setValue = 0
            showSp1:setVisible(true)
            showSp2:setVisible(false)
        end
        warLandVoApi:setJumpFlag(setValue)
    end
    local posY = G_is5x(200,40) + 100
    local touchBg = G_addSp(self.bgLayer, ccp(G_SW/2, posY), "newUI_label_blackBg.png", {touchNum=6, layerNum=self.layerNum, callFun=jumpTouch, anchorCcp=ccp(0.5, 0.5), childNum=3})
    showSp1 = G_addSp(touchBg, ccp(G_getW(touchBg)/2-40, G_getH(touchBg)/2), "newUI_checkBg_1.png", {noTouch=true,anchorCcp=ccp(0.5, 0.5), childNum=3, scale=0.8})
    showSp2 = G_addSp(touchBg, ccp(G_getPx(showSp1), G_getPy(showSp1)), "newUI_checkFlag_1.png", {noTouch=true,anchorCcp=ccp(0.455, 0.5), childNum=4, scale=0.8})
    G_addLb(touchBg, ccp(G_getPx(showSp1)+G_getW(showSp1)/2+10, G_getPy(showSp1)), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(18, 18), {anchorCcp=ccp(0,0.5), childNum=3})
    local jumpFlag = warLandVoApi:getJumpFlag()
    showSp2:setVisible(tonumber(jumpFlag) == 1)
end

function warLandLotteryDialog:initEff()
    
    local posTb = {ccp(G_SW/2, G_SH-300), ccp(125, G_SH-375), ccp(225, G_SH-535), ccp(420, G_SH-545), ccp(530, G_SH-395)}

    for k, v in pairs(posTb) do
        
        local effNode = G_addNode(self.bgLayer, posTb[k], {childNum=1})

        local acMove1 = CCMoveTo:create(1+math.random(2,5)*0.1, ccp(posTb[k].x, posTb[k].y + 3))
        local acMove2 = CCMoveTo:create(1+math.random(2,5)*0.1, ccp(posTb[k].x, posTb[k].y))
        local acSeq = CCSequence:createWithTwoActions(acMove1, acMove2)
        effNode:runAction(CCRepeatForever:create(acSeq))

        G_addOneEff(effNode, ccp(0, 0), 10, "warLand_lotteryEff_", {childNum = 1,delay = 0.1, anchorCcp=ccp(0.5,0.5), blendInfo={GL_SRC_ALPHA, GL_ONE}})

        G_addSp(effNode, ccp(0, 0), "warLand_lotteryTank_"..k..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
    end
end

-- 抽奖按钮
function warLandLotteryDialog:initBtn()
    
    if G_isNull(self.btnLayer) == false then
        self.btnLayer:removeFromParentAndCleanup(true)
        self.btnLayer = nil
    end
    
    self.btnLayer = CCLayer:create()
    self.btnLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.btnLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.btnLayer, 10)

    local btnPosY = G_is5x(200,40)

    -- 抽奖道具
    local costItem = FormatItem(warLandVoApi:getCfg("drawProp"), nil, true)[1]

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function rCallBack(rewardTb)
            if self and self:checkCanRefresh() == true then
                local params = {layerNum=self.layerNum+2, parent=self, rewardTb=rewardTb, skipFlag=tonumber(warLandVoApi:getJumpFlag()) == 1}
                G_showRewardGetActionSD(params)
            end
            -- 刷新道具信息
            self:initBtn()
        end
        local num = tag == 11 and 1 or 10
        local costItemNum = warLandVoApi:getLotteryCostNum(num)
        if warLandVoApi:getPropNum(costItem.key) < costItemNum then
            G_showTipsDialog(getlocal("crazytank_material_notenough",{costItem.name}))
            do return end
        end
        warLandVoApi:requestLottery(rCallBack, num)
    end

    -- 转1次
    local btnItem1, btnMenu, btnLb1 = G_addBtn(self.btnLayer, self.layerNum, ccp(0, 0), getlocal("warLand_lotteryBtn",{1}), "warLand_btn_lottery1.png", "warLand_btn_lottery1.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16), tag=11})
    btnItem1:setPosition(G_SW/2-150, btnPosY)

    if costItem then

        local hasNum = warLandVoApi:getPropNum(costItem.key)
        local needNum = warLandVoApi:getLotteryCostNum(1)

        local propNumBgSp1 = G_addSp(btnItem1, ccp(G_getW(btnItem1)/2, G_getH(btnItem1)-12), "newUI_label_blackBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=10})

        local iconSp = G_addItem(propNumBgSp1, self.layerNum, ccp(30,G_getH(propNumBgSp1)/2), 40, costItem, {anchorCcp=ccp(0,0.5),touchNum=5,isShowNum=false, isNoBg=true})

        local numLb = G_addWrapLb(propNumBgSp1, ccp(G_getPx(iconSp)+40, G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{FormatNumber(hasNum),needNum}), G_getLS(20,16), 135, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center"})

        if hasNum >= needNum then
            numLb:setColor(G_ColorEquipGreen)
        else
            numLb:setColor(G_ColorRedFlower)
        end
    end

    -- 转10次
    local btnItem2, btnLb2 = GetButtonItem6("warLand_btn_lottery2.png",btnHandler,getlocal("warLand_lotteryBtn",{10}),G_getLS(20,16),37)
    btnItem2:setPosition(G_SW/2+150, G_getPy(btnItem1))
    btnMenu:addChild(btnItem2)
    btnItem2:setTag(12)

    if costItem then

        local hasNum = warLandVoApi:getPropNum(costItem.key)
        local needNum = warLandVoApi:getLotteryCostNum(10)

        local propNumBgSp2 = G_addSp(btnItem2, ccp(G_getW(btnItem2)/2, G_getH(btnItem2)-12), "newUI_label_blackBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=10})

        local iconSp = G_addItem(propNumBgSp2, self.layerNum, ccp(30,G_getH(propNumBgSp2)/2), 40, costItem, {anchorCcp=ccp(0,0.5),touchNum=5,isShowNum=false, isNoBg=true})

        local numLb = G_addWrapLb(propNumBgSp2, ccp(G_getPx(iconSp)+40, G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{FormatNumber(hasNum),needNum}), G_getLS(20,16), 135, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center"})

        if hasNum >= needNum then
            numLb:setColor(G_ColorEquipGreen)
        else
            numLb:setColor(G_ColorRedFlower)
        end
    end
end
