-- 战争传记 属性、技能总览弹板
warTaleTVSD=newSmallDialog:new()

function warTaleTVSD:new()
    local nc={
        tabIdx = 1,
    }
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function warTaleTVSD:disposeOther()
    G_rj("public/warTale/warTale_sdBg_M.png")
end

function warTaleTVSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    -- 背景图
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_sdBg_M.png", ccp(self.dialogWidth/2,self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=1})
    self.bgSprite = bgSp
    local bgH = G_getH(bgSp)
    self.bgH = bgH
    self.bgW = G_getW(bgSp)
    -- 关闭按钮
    local function closeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end
    G_addBtn(bgSp, self.layerNum, ccp(516, bgH), "", "warTale_btnClose.png", "warTale_btnClose.png", closeFunc, {anchorCcp=ccp(0.5,0),childNum=1,touchNum=9})
    -- 标题
    self.titleLb:setVisible(false)

    local cfg = warTaleVoApi:getCfg()
    local vo = warTaleVoApi:getVo()
    -- local blockSp = G_addScale9Sp(self.bgSprite, ccp(self.bgW/2,self.bgH-80), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(460,G_SH-80), {anchorCcp=ccp(0.5,1),childNum=9,opacity=0,touchNum = 4, layerNum = self.layerNum})

    local function clickTab()
		if self.tabIdx==1 and self.tab1Btn and self.tab2Btn then
			self.tabIdx=2
			self.tab1Btn:setEnabled(true)
			self.tab2Btn:setEnabled(false)
            -- blockSp:setPosition(self.bgW/2,self.bgH-80)
		elseif self.tabIdx==2 and self.tab1Btn and self.tab2Btn then
			self.tabIdx=1
			self.tab2Btn:setEnabled(true)
			self.tab1Btn:setEnabled(false)
            -- blockSp:setPosition(ccp(9999,9999))
		end
		if self.tv then
			self.tv:reloadData()
		end
	end
    
    local tabArr = {getlocal("battlebuff_overview"), getlocal("warTale_lb35")}
    local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	local btnW1=225
	local midW1=5
	local sx=G_getCenterSx(self.bgW, btnW1, tabNum, midW1)
	local tabPosY = bgH - 35
	for k,v in pairs(tabArr) do
		local btnX = sx + (k-1)*(btnW1 + midW1)

		local picName,picNameDown = "warTale_tabBtn0.png", "warTale_tabBtn1.png"
		local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
        tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
		tabBtnItem:registerScriptTapHandler(clickTab)
		tabBtnItem:setPosition(ccp(btnX, tabPosY))
		tabBtn:addChild(tabBtnItem)
		self["tab"..k.."Btn"]=tabBtnItem

		local lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake(230,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setPosition(getCenterPoint(tabBtnItem))
		tabBtnItem:addChild(lb, 3)
	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	tabBtn:setPosition(ccp(0,0))
	bgSp:addChild(tabBtn, 2)

	if self.tabIdx==1 and self.tab1Btn and self.tab2Btn then
		self.tab1Btn:setEnabled(false)
		self.tab2Btn:setEnabled(true)
	elseif self.tabIdx==2 and self.tab1Btn and self.tab2Btn then
		self.tab2Btn:setEnabled(false)
		self.tab1Btn:setEnabled(true)
	end

    self.skillTb = {}
    for k, v in pairs(cfg.Tree) do
        for kk, vv in pairs(v.skill) do
            local temp = {}
            temp.skillKey = vv
            temp.taleType = k
            table.insert(self.skillTb,temp)
        end
    end
    local function getCellHFun(idx)
        if self.tabIdx==1 then
            local eachCellH = 35
            local titleH = 40
            if idx == 0 then
                return math.ceil(#warTaleVoApi:getValueKTb()/2)*eachCellH+titleH
            elseif idx == 1 then
                return math.ceil(#warTaleVoApi:getValueKTb2())*eachCellH+titleH
            elseif idx == 2 then
                return math.ceil(#warTaleVoApi:getValueKTb3())*eachCellH+titleH
            end
        else
            return 90
        end
    end
	local function getLenFun()
        if self.tabIdx==1 then
            return 3
        else
            return #self.skillTb
        end
    end
	local isMoved
    local tvY = 40
	local function callFun(cell,idx,cellH)
        if self.tabIdx==1 then
            self:tvHandler(cell,idx,cellH)
        else
            self:tvHandlerSkill(cell,idx,cellH)
        end
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = G_addTv2(self.bgSprite, ccp(0, tvY), self.layerNum, CCSizeMake(self.bgW, self.bgH-80-tvY), callFun, callFun2, nil, nil, {childNum=3,touchNum=3,getLenFun=getLenFun,getCellHFun=getCellHFun})
end

function warTaleTVSD:tvHandlerSkill(cell,idx,cellH)
    local cfg = warTaleVoApi:getCfg()
    local vo = warTaleVoApi:getVo()

    local skillKey = self.skillTb[idx+1].skillKey
    local taleType = self.skillTb[idx+1].taleType

    local function showActive()
        local function callBack()
            if self.tv then
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
        warTaleVoApi:showActiveDialog(skillKey,self.layerNum+1,taleType,callBack)
    end
    local skillBg = G_addScale9Sp(cell, ccp(self.bgW/2, cellH), "warTale_itemBg.png", CCRect(10,15,1,1), CCSizeMake(460, 80), {anchorCcp=ccp(0.5,1),childNum=1})
    
    local skillPic = warTaleVoApi:getSkillIcon(skillBg, ccp(45,G_getH(skillBg)/2), skillKey, 70, 1)
    G_addSp(skillPic, ccp(G_getW(skillPic),0), "warTale_fangdajing.png", {anchorCcp=ccp(1,0),childNum=2,layerNum=self.layerNum,touchNum=9,callFun=showActive})

    local skillTitleBg = G_addSp(skillBg, ccp(90,G_getH(skillBg)), "warTale_zgTitleBg1.png", {anchorCcp=ccp(0, 1),childNum=2})
    G_addLb(skillTitleBg, ccp(10,G_getH(skillTitleBg)/2), getlocal("warTale_skillName_"..skillKey).."  Lv."..warTaleVoApi:getSkillLv(skillKey), G_getLS(20, 18), {anchorCcp = ccp(0, 0.5),childNum=3})

    local desTv = G_addLabelView(skillBg, self.layerNum, ccp(90,5), CCSizeMake(G_getW(skillBg)-90-10, G_getH(skillBg)-G_getH(skillTitleBg)-10), getlocal("warTale_skillDesc_"..skillKey,warTaleVoApi:getSkillDescParam(skillKey,nil)), {fontsize=G_getLS(16, 16), fColor=G_ColorBlack, childNum=3, verticalTextAlignment=kCCVerticalTextAlignmentTop, lbType="left"})
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-9)
    desTv:setMaxDisToBottomOrTop(20)

    local blockSp = G_addScale9Sp(skillBg, ccp(90,5), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_getW(skillBg)-90-10, G_getH(skillBg)-G_getH(skillTitleBg)-10), {anchorCcp=ccp(0,0),childNum=9,opacity=0,touchNum = 4, layerNum = self.layerNum})
end

function warTaleTVSD:tvHandler(cell,idx,cellH)
    local bgX = 50
    local titleTb = {getlocal("warTale_lb30"), getlocal("warTale_lb7"), getlocal("property_dmg_reduce")}
    local typeIndex = idx+1

    local titleBg = G_addSp(cell, ccp(bgX,cellH), "warTale_zgTitleBg1.png", {anchorCcp=ccp(0,1)})
    local titleLb = G_addLb(titleBg, ccp(10,G_getH(titleBg)/2), titleTb[typeIndex], G_getLS(20,18), {anchorCcp = ccp(0, 0.5),childNum=2})

    if idx == 0 then
        local statTextTb = warTaleVoApi:getValueTextTb()
        local skvTb = warTaleVoApi:getValueKTb()
        for k, v in pairs(statTextTb) do
            local bgY = cellH-35-35*(math.ceil(k/2)-1)
            local temp1 = G_addLb(cell, ccp(0, bgY-15), v..": ", G_getLS(20, 18), {childNum = 3, anchorCcp = ccp(0, 0.5), fColor = ccc3(45,39,31)})
            local temp2 = G_addLb(cell, ccp(0, bgY-15), G_keepAttributeValue(skvTb[k], warTaleVoApi:getStatAddValueFromServer(nil,skvTb[k])[1], 2, true, true), G_getLS(20, 18), {childNum = 3, anchorCcp = ccp(0, 0.5), fColor = ccc3(163,95,15)})
            temp1:setPositionX((k%2==1) and bgX+20 or bgX+285)
            temp2:setPositionX(temp1:getPositionX() + G_getW(temp1) + 5)

            if k%2==1 then
                G_addScale9Sp(cell, ccp(bgX, bgY), "warTale_itemBg.png", CCRect(10,15,1,1), CCSizeMake(460, 30), {anchorCcp=ccp(0,1),childNum=1,touchNum=1,layerNum=self.layerNum})
            end
        end
    elseif idx == 1 then
        for k, v in pairs(warTaleVoApi:getValueKTb2()) do
            local cellBg = G_addScale9Sp(cell, ccp(bgX, cellH-35-35*(k-1)), "warTale_itemBg.png", CCRect(10,15,1,1), CCSizeMake(460, 30), {anchorCcp=ccp(0,1),childNum=1,touchNum=1,layerNum=self.layerNum})

            local temp1 = G_addLb(cellBg, ccp(20, G_getH(cellBg)/2), getlocal("statName_"..v)..": ", G_getLS(20, 18), {childNum = 3, anchorCcp = ccp(0, 0.5), fColor = ccc3(45,39,31)})
            local temp2 = G_addLb(cellBg, ccp(temp1:getPositionX()+G_getW(temp1)+5, G_getH(cellBg)/2), "+"..G_keepAttributeValue(v, warTaleVoApi:getStatAddValueFromServer2(v), 2, true, true), G_getLS(20, 18), {childNum = 3, anchorCcp = ccp(0, 0.5), fColor = ccc3(163,95,15)})
        end
    elseif idx == 2 then
        for k, v in pairs(warTaleVoApi:getValueKTb3()) do
            local cellBg = G_addScale9Sp(cell, ccp(bgX, cellH-35-35*(k-1)), "warTale_itemBg.png", CCRect(10,15,1,1), CCSizeMake(460, 30), {anchorCcp=ccp(0,1),childNum=1,touchNum=1,layerNum=self.layerNum})

            local temp1 = G_addLb(cellBg, ccp(20, G_getH(cellBg)/2), getlocal("statName_"..v)..": ", G_getLS(20, 18), {childNum = 3, anchorCcp = ccp(0, 0.5), fColor = ccc3(45,39,31)})
            local temp2 = G_addLb(cellBg, ccp(temp1:getPositionX()+G_getW(temp1)+5, G_getH(cellBg)/2), "-"..G_keepAttributeValue(v, warTaleVoApi:getStatAddValueFromServer2(v), 2, true, true), G_getLS(20, 18), {childNum = 3, anchorCcp = ccp(0, 0.5), fColor = ccc3(163,95,15)})
        end
    end
end