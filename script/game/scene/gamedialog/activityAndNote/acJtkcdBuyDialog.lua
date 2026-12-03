-- 军团开采队充值弹板
acJtkcdBuyDialog=smallDialog:new()

function acJtkcdBuyDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
	nc.dialogHeight = 710
	
    return nc
end

function acJtkcdBuyDialog:init(layerNum, confirmCallBack)

    self.layerNum=layerNum

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-6)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

	-- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-11)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
	dialogBg:addChild(self.closeBtn)
	local vo=acJtkcdVoApi:getAcVo()

	-- 标题
    local titleFontSize,titleFontColor = 24,ccc3(183,247,255)
    local titleLb=GetTTFLabel(getlocal("ac_jtkcd_lb6"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
	dialogBg:addChild(titleLb)
	
	local contentStartPosY = self.dialogHeight-closeBtnItem:getContentSize().height + 5
	-- 底下那层背景
	local contentBkg = G_addScale9Sp(dialogBg, ccp(self.dialogWidth*0.5, contentStartPosY), "ac_jtkcd_upgradeBkg.jpg", CCRect(260,455, 1, 1), CCSizeMake(self.dialogWidth-8, 510), {anchorCcp=ccp(0.5, 1), childNum=1})

	-- 背景上边的升级的内容
    local sy=G_getH(contentBkg)-20
    G_addWrapLb(contentBkg, ccp(self.dialogWidth*0.24, sy), getlocal("ac_jtkcd_lb10"), 20, 200, {anchorCcp=ccp(0.5, 1), lbType="center"})
    G_addSp(contentBkg, ccp(self.dialogWidth*0.24, sy-100), "ac_jtkcd_item_icon.png", {scale=1.1, anchorCcp=ccp(0.5,0.5)})

    G_addWrapLb(contentBkg, ccp(self.dialogWidth*0.75, sy), getlocal("ac_jtkcd_lb11"), 20, 200, {anchorCcp=ccp(0.5, 1), fColor=ccc3(255, 241, 195), lbType="center"})
	G_addSp(contentBkg, ccp(self.dialogWidth*0.75, sy-100), "ac_jtkcd_item_icon1.png", {scale=1.1, anchorCcp=ccp(0.5,0.5)})
	self:playArrow(contentBkg, self.dialogWidth*0.42, sy-100)


    local bgHeight = 140
	local fontSize = G_getLS(20,18)

	-- 上边的奖励内容
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-20, bgHeight))
    blackBg:setPosition(ccp(self.dialogWidth/2, contentStartPosY - 215))
	dialogBg:addChild(blackBg, 2)
	
	local titleBg = G_addSp(blackBg, ccp(G_getW(blackBg)/2, G_getH(blackBg)), "ac_jtkcd_awardTitleBg.png", {anchorCcp=ccp(0.5,1), childNum=1})
	G_addWrapLb(titleBg, ccp(G_getW(titleBg)/2, G_getH(titleBg)/2), getlocal("ac_jtkcd_lb7"), fontSize, G_getW(titleBg) - 10, {anchorCcp=ccp(0.5, 0.5), fColor=titleFontColor, lbType="center"})

	local cellWidth,cellHeight = 100,100
	local allCanGetAwardTb = acJtkcdVoApi:getAllCanGetAward()
	local rewardTb = {} -- 当前能够领取的全部进阶奖励
	for i = 1, #allCanGetAwardTb do
		local tempTb = FormatItem(allCanGetAwardTb[i])
		for k0, v0 in pairs(tempTb) do
			table.insert(rewardTb, v0)
		end
	end
    local cellNum = SizeOfTable(rewardTb)
    local listTv
    local function showAwardTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end
            local iconSp = G_getItemIcon(rewardTb[idx+1],80,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,true)
            iconSp:setPosition(cellWidth/2,cellHeight/2)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-8)
            cell:addChild(iconSp)

            if rewardTb[idx+1].type=="p" then
                G_showPropDetail2(rewardTb[idx+1].key,iconSp,nil,nil,self.layerNum + 1,nil,-326)
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd= LuaEventHandler:createHandler(showAwardTvCallBack)
    listTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(blackBg:getContentSize().width-10,cellHeight),nil)
    listTv:setTableViewTouchPriority(-(layerNum-1)*20-9)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(5, 10)
    listTv:setMaxDisToBottomOrTop(80)
	blackBg:addChild(listTv)
	
	-- 中间的一行描述
	local descLb=GetTTFLabelWrap(getlocal("ac_jtkcd_lb9"),G_t5,CCSizeMake(self.dialogWidth-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	descLb:setAnchorPoint(ccp(0.5, 1))
	descLb:setPosition(self.dialogWidth/2,blackBg:getPositionY() - blackBg:getContentSize().height - 10)
	dialogBg:addChild(descLb, 3)

	-- 下边的奖励内容
    local blackBg1=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg1:setAnchorPoint(ccp(0.5,1))
    blackBg1:setContentSize(CCSize(self.dialogWidth-20, bgHeight))
    blackBg1:setPosition(ccp(self.dialogWidth/2, descLb:getPositionY() - descLb:getContentSize().height - 10))
	dialogBg:addChild(blackBg1, 2)
	
	local titleBg1 = G_addSp(blackBg1, ccp(G_getW(blackBg1)/2, G_getH(blackBg1)), "ac_jtkcd_awardTitleBg.png", {anchorCcp=ccp(0.5,1), childNum=1})
	G_addWrapLb(titleBg1, ccp(G_getW(titleBg1)/2, G_getH(titleBg1)/2), getlocal("ac_jtkcd_lb8"), fontSize, G_getW(titleBg1) - 10, {anchorCcp=ccp(0.5, 0.5), fColor=titleFontColor, lbType="center"})

	local rewardTb1 = FormatItem(vo.acCfg.r2ShowList, true, true) -- 全部进阶奖励
    local cellNum = SizeOfTable(rewardTb1)
    local listTv1
    local function showAwardTvCallBack1(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end
            local iconSp = G_getItemIcon(rewardTb1[idx+1],80,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,true)
            iconSp:setPosition(cellWidth/2,cellHeight/2)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-8)
            cell:addChild(iconSp)

            if rewardTb1[idx+1].type=="p" then
                G_showPropDetail2(rewardTb1[idx+1].key,iconSp,nil,nil,self.layerNum + 1,nil,-326)
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showAwardTvCallBack1)
    listTv1=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(blackBg1:getContentSize().width-10,cellHeight),nil)
    listTv1:setTableViewTouchPriority(-(layerNum-1)*20-9)
    listTv1:setAnchorPoint(ccp(0,0))
    listTv1:setPosition(5, 10)
    listTv1:setMaxDisToBottomOrTop(80)
	blackBg1:addChild(listTv1)

	-- 购买按钮  买和没买两个状态
	local function btnCallback()
        if vo.u == 0 then
            local parStr=(zgmatchCfg.jtkcd+vo.acCfg.charge-1)
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                local function callBack()
                end
                acJtkcdVoApi:zgTest(parStr, callBack)
                ----- 直购测试接口 --------
            else
                G_goZeroPay(vo.acCfg.charge,parStr,self.layerNum)
            end

        end
        close()
        if confirmCallBack then
			confirmCallBack()
		end
	end
	local buyState = vo.u
	local btnStr = ""
	local btnCanTouch = true
	if buyState == 0 then
		local moneyNum = G_getMoney_ac(vo.acCfg.charge)
        local payCfg=G_getPayCfg("platCfgStoreCfg")
		local moneyType = payCfg.moneyType[GetMoneyName()]
		btnStr = getlocal("ac_dybjj_lb1",{moneyNum, moneyType})
	else
		btnCanTouch = false
		btnStr = getlocal("hasBuy")
	end
	-- local btnItem = GetButtonItem("ac_common_btn7.png","ac_common_btn8.png","ac_common_btn8.png", btnCallback, nil, " ", G_getLS(22,18))

	-- local btnMenu = CCMenu:createWithItem(btnItem);
	-- btnMenu:setPosition(ccp(G_getW(dialogBg)/2, 45))
	-- btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 8);
	-- dialogBg:addChild(btnMenu, 2)

	-- local btnLabel = GetTTFLabel(btnStr, G_getLS(25,20))
	-- btnLabel:setAnchorPoint(ccp(0.5, 0.5))
	-- btnLabel:setPosition(btnItem:getContentSize().width/2, btnItem:getContentSize().height/2)
	-- btnItem:addChild(btnLabel, 2)
    -- btnItem:setEnabled(btnCanTouch)

    local fontSize = G_getLS(20,16)
    local btnBuy = G_addBtn(dialogBg, self.layerNum, ccp(G_getW(dialogBg)/2, 45), btnStr, "ac_common_btn7.png", "ac_common_btn8.png", btnCallback, {anchorCcp=ccp(0.5, 0.5), fsize=fontSize, touchNum=8})
    btnBuy:setEnabled(btnCanTouch)

    -- 按钮上面的一行文本
    local getGoldNum=G_getGold_ac(vo.acCfg.charge) -- 奖励钻石的数量
    G_addWrapLb(dialogBg, ccp(G_getW(dialogBg)/2, btnBuy:getPositionY() + btnBuy:getContentSize().height + 25), getlocal("ac_jtkcd_lb13", {getGoldNum}), 20, 500, {anchorCcp=ccp(0.5, 0), lbType="center"})

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-6)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

-- 动画
function acJtkcdBuyDialog:playArrow(parent, sx, sy)
    self.mvTb={}
    local startX=sx
    for i=1,3 do
        self.mvTb[i]={}
        local sp1=CCSprite:createWithSpriteFrameName("accessoryArrow1.png")
        sp1:setPosition(startX + (i - 1)*36,sy)
        parent:addChild(sp1)
        self.mvTb[i][1]=sp1
        local sp2=CCSprite:createWithSpriteFrameName("accessoryArrow2.png")
        sp2:setOpacity(0)
        sp2:setPosition(startX + (i - 1)*36,sy)
        parent:addChild(sp2)
        self.mvTb[i][2]=sp2
    end
    self.actionSp=0
    local function onActionEnd()
        self.actionSp=self.actionSp + 1
        if(self.actionSp>3)then
            self.actionSp=1
        end
        local fadeOut=CCFadeOut:create(0.5)
        local delay=CCDelayTime:create(0.5)
        local callFunc=CCCallFunc:create(onActionEnd)
        local fadeIn=CCFadeIn:create(0.5)
        local acArr2=CCArray:create()
        acArr2:addObject(fadeIn)
        acArr2:addObject(delay)
        acArr2:addObject(fadeOut)
        local seq2=CCSequence:create(acArr2)
        self.mvTb[self.actionSp][2]:runAction(seq2)
        local acArr=CCArray:create()
        acArr:addObject(fadeOut)
        acArr:addObject(delay)
        acArr:addObject(callFunc)
        acArr:addObject(fadeIn)
        local seq=CCSequence:create(acArr)
        self.mvTb[self.actionSp][1]:runAction(seq)
    end
    onActionEnd()
end

function acJtkcdBuyDialog:dispose()
    -- self.dialogWidth = 500
    -- self.dialogHeight = 300
	-- self = nil
end