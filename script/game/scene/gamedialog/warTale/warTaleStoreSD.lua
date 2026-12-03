-- 战争传记 仓库弹板
warTaleStoreSD=newSmallDialog:new()

function warTaleStoreSD:new()
    local nc={
        tabIdx = 1,
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function warTaleStoreSD:disposeOther()
    G_rj("public/warTale/warTale_sdBg_M.png")
end

function warTaleStoreSD:clickTab(idx)
    local vo = warTaleVoApi:getVo()
    for k, v in pairs(self.tabBtnTb) do

        if v:getTag()==idx then
            v:setEnabled(false)
            self.tabIdx=idx+1
            self.itemTb = FormatItem(warTaleVoApi:getBagData()[self.tabIdx],nil,true)

            if #self.itemTb == 0 then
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

function warTaleStoreSD:initContent()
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

    local vo = warTaleVoApi:getVo()
    self.itemTb = FormatItem(warTaleVoApi:getBagData()[self.tabIdx],nil,true)

    self.noItemLb = G_addLb(bgSp, getCenterPoint(bgSp), getlocal("warTale_store_noitem"), G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5),childNum=4, fColor=ccc3(34, 43, 61)})

    -- 页签按钮
    self.tabBtnTb = {}
    local function clickTab(tag,obj)
        self:clickTab(tag)
	end
    local tabBtn=CCMenu:create()
    local tabNum = 5
	local btnW1=100
	local midW1=2
	local sx=G_getCenterSx(self.bgW, btnW1, tabNum, midW1)
	local tabPosY = bgH - 90
    local tabIndex=0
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

    self:clickTab(0)


    local cellH = 120
	local function getLenFun()
        return math.ceil(#FormatItem(warTaleVoApi:getBagData()[self.tabIdx],nil,true)/4)
    end
	local isMoved
	local function callFun(cell,idx,cellH)
		self:tvHandler(cell,idx,cellH)
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = G_addTv2(self.bgSp, ccp(0, 40), self.layerNum, CCSizeMake(self.bgW,bgH-170-40), callFun, callFun2, cellH, nil, {childNum=3,touchNum=5,getLenFun=getLenFun})
    
    -- 防止点穿
    G_addScale9Sp(bgSp, ccp(0, 0), "BlackAlphaBg.png", CCRect(4,4,1,1), CCSizeMake(self.bgW, G_SH), {anchorCcp=ccp(0,1),childNum=5,callFun=function ()end,layerNum=self.layerNum,touchNum=8,opacity=0})
end

function warTaleStoreSD:tvHandler(cell,idx,cellH)
    -- local vo = warTaleVoApi:getVo()
    -- local itemTb = FormatItem(warTaleVoApi:getBagData()[self.tabIdx],nil,true)
    if #self.itemTb == 0 then
    else
        local iconSize = 100
        local iconInterval = 10
        local iconBeginX = (self.bgW-iconSize*4-iconInterval*3)/2
        for i = 1, 4, 1 do
            if self.itemTb[idx*4+i] then
                local itemInfo = self.itemTb[idx*4+i] 
                local iconX = iconBeginX+(iconSize+iconInterval)*(i-1)+iconSize/2
                -- 图标
                local itemIcon = G_getItemIcon(itemInfo, iconSize, true, self.layerNum)
                itemIcon:setTouchPriority(-(self.layerNum-1)*20-4)
                itemIcon:setAnchorPoint(ccp(0.5,1))
                itemIcon:setPosition(ccp(iconX, cellH))
                cell:addChild(itemIcon, 1)

                -- 数量                
                local numBg = G_addScale9Sp(cell, ccp(itemIcon:getPositionX()+iconSize/2-5,itemIcon:getPositionY()-iconSize+5), "warTale_itemNumBg.png", CCRect(20,7,1,1), CCSizeMake(50, 20), {anchorCcp=ccp(1, 0),childNum=3})
                local itemNum = G_addLb(numBg, ccp(G_getW(numBg)/2, G_getH(numBg)/2), "x"..FormatNumber(itemInfo.num), 20, {anchorCcp = ccp(0.5, 0.5), childNum=1})

                -- 名字
                -- G_addWrapLb(cell, ccp(iconX,itemIcon:getPositionY()-iconSize-5), itemInfo.name, G_getLS(20, 18), 95,{childNum=2,anchorCcp = ccp(0.5, 1),lbType="center", fColor=ccc3(34, 43, 61)})
            end
        end
    end
end