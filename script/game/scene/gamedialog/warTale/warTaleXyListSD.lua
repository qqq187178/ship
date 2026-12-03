-- 心愿单
warTaleXyListSD=newSmallDialog:new()

function warTaleXyListSD:new()
    local nc={
        tabIdx = 1,
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function warTaleXyListSD:disposeOther() 
end

function warTaleXyListSD:clickTab(idx)
    local vo = warTaleVoApi:getVo()
    for k, v in pairs(self.tabBtnTb) do

        if v:getTag()==idx then
            v:setEnabled(false)
            self.tabIdx=idx
            local itemTb = FormatItem(self:getShowItem(),nil,true)
            
            if #itemTb == 0 then
                self.noItemLb:setVisible(true)
            else
                self.noItemLb:setVisible(false)
            end
            if self.tv then
                self.tv:reloadData()
            end
        else
            v:setEnabled(true)
        end
    end
end

function warTaleXyListSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    -- 背景图
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_sdBg_M.png", ccp(self.dialogWidth/2,self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local bgH = G_getH(bgSp)
    self.bgSp = bgSp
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
        self:close()
    end
    G_addBtn(bgSp, self.layerNum, ccp(516, bgH), "", "warTale_btnClose.png", "warTale_btnClose.png", closeFunc, {anchorCcp=ccp(0.5,0),childNum=1,touchNum=8})
    -- 标题
    self.titleLb:setVisible(false)
    local titleBg = G_addSp(bgSp, ccp(self.bgW/2, bgH-40), "warTale_sdTitleBg.png", {childNum=2,anchorCcp=ccp(0.5, 1)})
    G_addLb(titleBg, getCenterPoint(titleBg), self.titleStr, G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5)})
    G_addSp(bgSp, ccp(self.bgW/2, titleBg:getPositionY()-G_getH(titleBg)-5), "warTale_sdTitleLine.png", {childNum=2,anchorCcp=ccp(0.5, 1)})

    self.tabBtnTb = {}
    local function clickTab(tag,obj)
        if warTaleVoApi:getSubTaleIsUnlocked(tag) == false then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("warTale_lb15"), 30)
            return
        end
        self:clickTab(tag)
	end

    self.noItemLb = G_addLb(bgSp, getCenterPoint(bgSp), getlocal("warTale_store_noitem"), G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5),childNum=4, fColor=ccc3(34, 43, 61)})

    local tabBtn=CCMenu:create()
    local tabNum = 4
	local btnW1=111
	local midW1=2
	local sx=G_getCenterSx(self.bgW, btnW1, tabNum, midW1)
	local tabPosY = bgH - 90
    local tabIndex=1
	for i = 1, tabNum, 1 do
		local btnX = sx + (i-1)*(btnW1 + midW1)

		local picName,picNameDown = "warTale_storeTab0.png", "warTale_storeTab1.png"
		local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
		tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
		tabBtnItem:registerScriptTapHandler(clickTab)
		tabBtnItem:setPosition(ccp(btnX, tabPosY))
        tabBtnItem:setScaleX(btnW1/G_getW(tabBtnItem))
		tabBtn:addChild(tabBtnItem)
		self.tabBtnTb[i]=tabBtnItem
        tabBtnItem:setTag(tabIndex)


		local lb=GetTTFLabelWrap(getlocal("warTale_storeTabLb"..i),G_getLS(20,18),CCSizeMake(230,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setPosition(ccp(btnX, tabPosY-20))
		bgSp:addChild(lb, 3)
        tabIndex = tabIndex + 1
	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
	tabBtn:setPosition(ccp(0,0))
	bgSp:addChild(tabBtn, 2)

    self:clickTab(1)

    local tvY = 115
    local tvH = self.bgH-140-tvY
    local cellH = 135
	local function getLenFun()
        return math.ceil(#FormatItem(self:getShowItem(),nil,true)/4)
    end
	local isMoved
	local function callFun(cell,idx,cellH)
		self:tvHandler(cell,idx,cellH)
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = G_addTv2(self.bgSp, ccp(0, tvY), self.layerNum, CCSizeMake(self.bgW, tvH), callFun, callFun2, cellH, nil, {childNum=3,touchNum=3,getLenFun=getLenFun})
end

function warTaleXyListSD:getShowItem()
    local result = {me={}}
    for k, v in pairs(warTaleVoApi:getCfg().ca) do
        if v.isIlist and v.isIlist == 1 and warTaleVoApi:getSubTaleIsUnlocked(tonumber(string.sub(k,2,2))) == true and tonumber(string.sub(k,2,2)) == self.tabIdx then
            local temp = {}
            temp[k] = 1
            table.insert(result.me,temp)
        end
    end
    return result
end

function warTaleXyListSD:tvHandler(cell,idx,cellH)
    local vo = warTaleVoApi:getVo()
    local itemTb = FormatItem(self:getShowItem(),nil,true)
    local lineNum = 4
    if #itemTb == 0 then
        self.noItemLb:setVisible(true)
    else
        self.noItemLb:setVisible(false)
        for i = 1, lineNum, 1 do
            local itemIndex = idx*lineNum+i
            if itemTb[itemIndex] then
                local function sureFun()
                    self.dataTb.sureCallFun(itemTb[itemIndex])
                    self:closeNew()
                end
                local iconSize = 80
                local iconX = 85+105*(i-1)
                G_addItem(cell, self.layerNum, ccp(85+105*(i-1),cellH), iconSize, itemTb[itemIndex], {anchorCcp=ccp(0,1),touchNum=4,childNum=1,isShowTip=false,callFun=sureFun})
                local nameLb = G_addWrapLb(cell, ccp(iconX+iconSize/2, cellH-82), itemTb[itemIndex].name, G_getLS(18, 16), 100,{anchorCcp = ccp(0.5, 1),lbType="center"})
                nameLb:setColor(ccc3(34, 43, 61))
            end
        end
    end
end