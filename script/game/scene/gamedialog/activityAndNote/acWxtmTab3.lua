-- 五星同盟排行榜tab
acWxtmTab3={}

--tableviewLayer
local newPageLayer = {
    
}

function newPageLayer:new()
    local nc = {
        layerNum = nil,
        bgLayer = nil,
        size = nil,
        pos = nil,
        previousPos = nil,
        scrollLayer = nil,
        cellSize = nil,
        originX = 0,
        index = 0,
        cellNum = 0,
        cellInterval = 30,
        scale = 0,
        sType = 0,
        sprites = {},
        smooth = 0.15,
    }
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

-- 该控件只能使用左下角为锚点 pos:接收触摸事件的区域原点
function newPageLayer:initTableViewLayer(pos, size, pages, callback, touchPrior)
    self.callback = callback
    self.pos = pos
    self.index = 1
    self.scale = scale
    self.sType = sType
    
    self.cellInterval = 10
    self.size = CCSizeMake((size.width) * #pages, size.height)
    self.cellSize = CCSizeMake(size.width, size.height)
    self.cellNum = #pages
    
    self.scrollLayer = CCLayer:create()
    self.scrollLayer:setVisible(true)
    self.scrollLayer:setContentSize(self.size)
    self.scrollLayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.scrollLayer:registerScriptTouchHandler(tmpHandler, false, touchPrior, false)
    self.scrollLayer:setTouchPriority(touchPrior)
    self.scrollLayer:setPositionX(G_VisibleSizeWidth / 2 - self.cellSize.width / 2)
    
    function temp(...)
        -- body
    end
    
    for i = 1, self.cellNum do
        -- local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
        -- touchDialogBg:setContentSize(CCSizeMake(size.width - self.cellInterval, size.height))
        -- touchDialogBg:setOpacity(180)
        -- touchDialogBg:setPositionX((i - 1) * self.cellSize.width + self.cellInterval / 2)
        -- touchDialogBg:setAnchorPoint(ccp(0, 0))
        -- self.scrollLayer:addChild(touchDialogBg)
        
        pages[i]:setPosition((i - 1) * self.cellSize.width + self.cellSize.width / 2, self.cellSize.height / 2)
        self.scrollLayer:addChild(pages[i], 1)
    end
    
    local infoBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(1, 1, 1, 1), temp)
    infoBgSp:setContentSize(self.size)
    infoBgSp:setAnchorPoint(ccp(0, 0))
    infoBgSp:setPosition(ccp(0, 0))
    infoBgSp:setVisible(false)
    
    self.scrollLayer:addChild(infoBgSp)
    
    self.bgLayer = CCLayer:create()
    self.bgLayer:addChild(self.scrollLayer)
    
    -- local arrowFrame = LuaCCScale9Sprite:createWithSpriteFrameName("allianceFrame.png", CCRect(50, 32, 10, 10), temp)
    -- arrowFrame:setContentSize(CCSizeMake(size.width, self.size.height + 15))
    -- arrowFrame:setAnchorPoint(ccp(0.5, 0))
    -- arrowFrame:setPosition(ccp(G_VisibleSizeWidth / 2, -5))
    -- self.bgLayer:addChild(arrowFrame)
    
    -- local arrow = CCSprite:createWithSpriteFrameName("allianceArrow.png")
    -- arrow:setAnchorPoint(ccp(0.5,0))
    -- arrow:setPosition(ccp(G_VisibleSizeWidth/2,4-5-yPosOffset))
    -- self.bgLayer:addChild(arrow)
    
    return self.bgLayer
end

function newPageLayer:touchEvent(fn, x, y, touch)
    local pos = self.pos
    local rect = self.size
    if fn == "began" then
        if(x > pos.x and y > pos.y and x < (pos.x + rect.width) and y < (pos.y + rect.height))then
            self.previousPos = ccp(x, y)
            self.scrollLayer:stopAllActions()
            self.scrollLayer:setPositionX(G_VisibleSizeWidth / 2 - self.cellSize.width / 2 - self.cellSize.width * (self.index - 1))
            self.originX = self.scrollLayer:getPositionX()
            return true
        end
        return false
    elseif fn == "moved" then
        self.scrollLayer:setPosition(ccp(self.scrollLayer:getPositionX() + (x - self.previousPos.x), self.scrollLayer:getPositionY()--[[+(y-self.previousPos.y)]]))
        
        self.previousPos = ccp(x, y)
    elseif fn == "ended" then
        local moveDistance = self.scrollLayer:getPositionX() - self.originX
        local moveStep = G_roundOff(moveDistance / self.cellSize.width)
        
        if(moveDistance < 5 and moveDistance > -5)then -- 点击而不是拖动
            if(x > G_VisibleSizeWidth * (4 / 5) and self.index + 1 <= self.cellNum)then -- 向左滑动一格
                self.index = self.index + 1
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth, ccp(self.originX - self.cellSize.width * 1, self.scrollLayer:getPositionY())))
            elseif(x < G_VisibleSizeWidth * (1 / 5) and self.index - 1 >= 1)then -- 向右滑动一格
                self.index = self.index - 1
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth, ccp(self.originX + self.cellSize.width * 1, self.scrollLayer:getPositionY())))
            else
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth, ccp(self.originX, self.scrollLayer:getPositionY())))
            end
        else
            if(self.index - moveStep > self.cellNum)then -- 向左拖动到头
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth, ccp(G_VisibleSizeWidth / 2 - self.size.width + self.cellSize.width / 2, self.scrollLayer:getPositionY())))
                self.index = self.cellNum
            elseif(self.index - moveStep < 1)then -- 向右拖动到头
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth, ccp(G_VisibleSizeWidth / 2 - self.cellSize.width / 2, self.scrollLayer:getPositionY())))
                self.index = 1
            else
                self.index = self.index - moveStep
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth, ccp(self.originX + self.cellSize.width * moveStep, self.scrollLayer:getPositionY())))
            end
        end
        
        -- print(moveStep,self.index)
        -- allianceFlagVoApi:setUI(self.sType,self.index)
        self.callback(self.index)
    end
end

function newPageLayer:setIndex(index)
    self.scrollLayer:stopAllActions()
    self.index = index
    self.scrollLayer:runAction(CCMoveTo:create(self.smooth, ccp(G_VisibleSizeWidth / 2 - self.cellSize.width / 2 - self.cellSize.width * (index - 1), self.scrollLayer:getPositionY())))
    -- self.scrollLayer:setPositionX(G_VisibleSizeWidth / 2 - self.cellSize.width / 2 - self.cellSize.width * (index - 1))
end

function acWxtmTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.tv = nil   -- tableview
    nc.isMoved = false -- tableview是否在移动
    nc.layerNum = nil -- 层级
    nc.bgSize = nil
    nc.parent = nil
    nc.curIdx = 1 -- 第几天
    nc.pageBtn = {} -- 底下的小圆点
    nc.pageBtnCur = {}
    nc.pageBtn_canGet = {} -- 绿色的小圆点
    nc.rankDataTb = {} -- 排行榜数据
    nc.layerTb = nil
    nc.contentTvTb = {}
    nc.allTabs = nil
    nc.selectedTabIndex = 1
    nc.tickNum=0

    spriteController:addPlist("public/acZlhk/acZlhkImages.plist")
    spriteController:addTexture("public/acZlhk/acZlhkImages.pvr.ccz")

    return nc
end


--bgSrc:9宫格背景图片 size:对话框大小 边缘设置:inRect layerNum:层次 title:标题 
function acWxtmTab3:init(layerNum,parent,size)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.bgSize = CCSizeMake(size.width,size.height-115)
    --self.bgLayer:setContentSize(self.bgSize)

    local function callFun()
        self.isToday=acWxtmVoApi:isToday()
        self:initTableView()
    end
    callFun()
    return self.bgLayer
end

function acWxtmTab3:updateRankData()
    local function callFunc(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wxtm then
            self.tickNum = 0
            acWxtmVoApi:updateData(sData.data.wxtm)
            self.rankDataTb[1] = sData.data.wxtm.decRank
            self.rankDataTb[2] = sData.data.wxtm.recRank
            self.rankDataTb[3] = sData.data.wxtm.aRank
            self:initRankContent()
            self:refreshBottom()
        end
    end
    socketHelper:wxtm_rank(self.curIdx, callFunc)
end

function acWxtmTab3:initTableView()
    local vo=acWxtmVoApi:getAcVo()
    self.cellHeight = 150
    self.cellWidth = 563


    local downNode = LuaCCScale9Sprite:createWithSpriteFrameName("ac_wxtm_rank_bottom.png", CCRect(124, 42, 1, 2),function()end)
    downNode:setAnchorPoint(ccp(0.5, 0))
    downNode:setPosition(ccp(self.bgLayer:getContentSize().width / 2, 75))
    downNode:setContentSize(CCSize(640, 86))
    self.bgLayer:addChild(downNode)
    -- 造成伤害
    local hurtLb = G_addWrapLb(self.bgLayer, ccp(30, 80), "  ", G_getLS(20,16), self.bgSize.width - 280, {anchorCcp=ccp(0, 0), lbType="left"})
    self.hurtLb = hurtLb
    -- 奖项
    local rewardLb = G_addWrapLb(self.bgLayer, ccp(30, hurtLb:getPositionY() + G_getH(hurtLb) + 5), "  ", G_getLS(20,16), self.bgSize.width - 280, {anchorCcp=ccp(0, 0), lbType="left"})
    self.rewardLb = rewardLb
    -- 按钮
    local function refreshFun()
        self:updateRankData()
    end
    local btnRefresh = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width - 20, hurtLb:getPositionY()), getlocal("dailyTaskFlush"), "ac_wxtm_btny.png", "ac_wxtm_btny.png", refreshFun, {anchorCcp=ccp(1, 0), touchNum = 6})
    self.btnRefresh = btnRefresh

    local function drawFun()
        -- 没到当天的领奖时间
        if self.curIdx == acWxtmVoApi:getAcDays() then
            local zeroTime = G_getWeeTs(base.serverTime)
            if base.serverTime < zeroTime + 86400 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_Hfdz_task_tab2_lb7"),30)
                do return end
            end
        end

        local function callFunc(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.wxtm then
                acWxtmVoApi:updateData(sData.data.wxtm)
                FormatItem2(sData.data.wxtm.reward,true,true)
                self:refreshBottom(self.curIdx)
            end
        end
        local awardType = self.selectedTabIndex
        socketHelper:wxtm_getRankReward(self.curIdx, awardType, callFunc)
    end
    local btnReward = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width - 20 - 10 - G_getW(btnRefresh), hurtLb:getPositionY()), "", "ac_wxtm_btng.png", "ac_wxtm_btng.png", drawFun, {anchorCcp=ccp(1, 0), lbTag=1000, touchNum = 6})
    self.btnReward = btnReward

    -- 中间的pageView
    local lbHeight = G_getH(rewardLb) + G_getH(hurtLb) + 20 + 70
    local viewWidth = 640
    local viewHeight = self.bgLayer:getContentSize().height - 5 - lbHeight - 120

    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    tvBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    tvBg:setContentSize(CCSizeMake(viewWidth, viewHeight))
    tvBg:setOpacity(0)
    tvBg:setAnchorPoint(ccp(0, 0))
    tvBg:setPosition(0, lbHeight)
    self.bgLayer:addChild(tvBg, 1)
    self.tvBg = tvBg

    self.centerBgSize = tvBg:getContentSize()

    -- 上面的一行描述
    local descLb = G_addWrapLb(tvBg, ccp(self.centerBgSize.width/2, self.centerBgSize.height - 100), "", G_getLS(20,14), self.centerBgSize.width - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    self.descLb = descLb
    -- 页签按钮
    self.allTabs={}
    local tabBtn=CCMenu:create()
    local tabStrTb = {getlocal("ac_wxtm_subTab1"),getlocal("ac_wxtm_subTab2"),getlocal("ac_wxtm_subTab3")}

    local btnW1=213
    local midW1=1
    local sx= G_getCenterSx(640, btnW1, 3, midW1)

    for k,v in pairs(tabStrTb) do
        local function tabClick()
            return self:tabClick(k)
        end
        local tabBtnItem = CCMenuItemImage:create("ac_wxtm_smallTabBtn.png","ac_wxtm_smallTabBtn_down.png","ac_wxtm_smallTabBtn_down.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1), self.centerBgSize.height-tabBtnItem:getContentSize().height - 40))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,G_getLS(22,18),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(31)
        tabBtnItem:addChild(lb)
    end
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    tabBtn:setPosition(ccp(0,0))
    tvBg:addChild(tabBtn)
    -- 防止上边点穿
    local touchBlock1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchBlock1:setContentSize(CCSizeMake(self.centerBgSize.width, 75))
    touchBlock1:setTouchPriority(-(self.layerNum-1)*20-5)
    touchBlock1:setOpacity(0)
    touchBlock1:setPosition(G_getW(self.bgLayer)/2, G_getH(self.tvBg) + lbHeight)
    touchBlock1:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(touchBlock1)

    self.allTabNum = SizeOfTable(self.allTabs)
    local pos = ccp(0, 0)

    local clipper = CCClippingNode:create()
    clipper:setAnchorPoint(ccp(0, 0))
    clipper:setInverted(false)
    local stencilLeft = CCDrawNode:getAPolygon(CCSizeMake(viewWidth, viewHeight), 1, 1)
    clipper:setStencil(stencilLeft) --遮罩
    clipper:setPosition(ccp(pos.x, pos.y))
    tvBg:addChild(clipper,1)
    
    local pages = {}
    for i = 1, vo.acCfg.days do
        local page = CCLayer:create()
        self:initPage(page, i)
        table.insert(pages, page)
    end
    
    local function pageMoveCallback(idx)
        if(self.curIdx ~= idx)then
            self.curIdx = idx
            self:refreshPageSign(idx)
        end
    end
    
    local tbLayer1 = newPageLayer:new()
    local size = CCSizeMake(viewWidth, viewHeight)
    local cellLayer = tbLayer1:initTableViewLayer(pos, size, pages, pageMoveCallback, -(self.layerNum - 1) * 20 - 3)
    cellLayer:ignoreAnchorPointForPosition(false)
    cellLayer:setAnchorPoint(ccp(0, 0))
    cellLayer:setPosition(pos.x, pos.y)
    clipper:addChild(cellLayer)
    
    -------------------------------------------------------------------
    
    local function clickPageHandler(object, name, tag)
        local idx = tag - 1000
        self.curIdx = idx
        tbLayer1:setIndex(idx)
        
        self:refreshPageSign(idx)
    end
    for i = 1, vo.acCfg.days do
        local pageBtnCur = LuaCCSprite:createWithSpriteFrameName("ac_wxtm_dotLight.png", clickPageHandler)
        pageBtnCur:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        pageBtnCur:setPosition(200 + (i - 1) * 50, 200)
        self.bgLayer:addChild(pageBtnCur, 10)
        pageBtnCur:setVisible(false)
        pageBtnCur:setTag(i + 1000)
        self.pageBtnCur[i] = pageBtnCur
        
        local pageBtn = CCSprite:createWithSpriteFrameName("ac_wxtm_dotDark.png")
        pageBtn:setPosition(200 + (i - 1) * 50, 200)
        self.bgLayer:addChild(pageBtn,8)
        self.pageBtn[i] = pageBtn

        local pageBtn_canGet = CCSprite:createWithSpriteFrameName("ac_wxtm_dotGreen.png")
        pageBtn_canGet:setPosition(200 + (i - 1) * 50, 200)
        self.bgLayer:addChild(pageBtn_canGet,9)
        self.pageBtn_canGet[i] = pageBtn_canGet
        self.pageBtn_canGet[i]:setVisible(false)
    end
    
    local arrow1 = CCSprite:createWithSpriteFrameName("ac_wxtm_arrowLeft.png")
    arrow1:setPosition(0, self.bgSize.height/2)
    arrow1:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(arrow1,1)
    self.arrow1 = arrow1
    
    local arrow2 = CCSprite:createWithSpriteFrameName("ac_wxtm_arrowRight.png")
    arrow2:setPosition(self.bgSize.width, self.bgSize.height/2)
    arrow2:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(arrow2,1)
    self.arrow2 = arrow2

    -- 今天是活动第几天
    if vo then -- todo
        local todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(vo.st)) / 86400) + 1
        print("todayIdx", todayIdx)
        self.curIdx = math.min(todayIdx, vo.acCfg.days)
        self:refreshPageSign(self.curIdx)
        tbLayer1:setIndex(self.curIdx)
    end

    self:initRankContent()

    self:tabClick(1)
    -- 防止下边点穿
    local touchBlock2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchBlock2:setContentSize(CCSizeMake(self.centerBgSize.width, self.btnReward:getPositionY()))
    touchBlock2:setTouchPriority(-(self.layerNum-1)*20-3)
    touchBlock2:setOpacity(0)
    touchBlock2:setPosition(0, 0)
    touchBlock2:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(touchBlock2)
            
end

function acWxtmTab3:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    if self.rankSprie and tolua.cast(self.rankSprie, "CCSprite") then
        if idx == 3 then
            self.rankSprie:setVisible(true)
        else
            self.rankSprie:setVisible(false)
        end
    end
    for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            if tabBtnLabel then
                
                tabBtnLabel:setColor(ccc3(205, 253, 255))
            end
        else
            v:setEnabled(true)
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            if tabBtnLabel then
                tabBtnLabel:setColor(ccc3(205, 253, 255))
            end
        end
    end
    self:switchTab(idx)
end

function acWxtmTab3:switchTab(tabIdx)
    if tabIdx==nil then
        tabIdx=1
    end
    self:refreshBottom(self.curIdx, tabIdx)
    for i=1,self.allTabNum do
        if(i==tabIdx)then
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(0, 0))
                self.layerTb[i]:setVisible(true)
            end
        else
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(999333,0))
                self.layerTb[i]:setVisible(false)
            end
        end
    end
    local vo = acWxtmVoApi:getAcVo()
    local descStr = " "
    if self.selectedTabIndex == 1 then
        descStr = getlocal("ac_wxtm_lb9", {FormatNumber(vo.acCfg.rankNeedDmg)})
    elseif self.selectedTabIndex == 2 then
        descStr = getlocal("ac_wxtm_lb31", {FormatNumber(vo.acCfg.rankNeedRecover)})
    end
    self.descLb:setString(descStr)
end

-- 排行数据
function acWxtmTab3:initRankContent()
	local vo = acWxtmVoApi:getAcVo()
	local fontSize = G_getLS(20,18)
    if self.layerTb==nil then
		self.layerTb = {}
		local layerCount = 3
        local tvWidth = self.centerBgSize.width
        local tvHeight = self.centerBgSize.height - 75
        
        local selfAlliance=allianceVoApi:getSelfAlliance()
		local selfAid
		if(selfAlliance~=nil)then
			selfAid=selfAlliance.aid
		else
			selfAid = 0
        end
        self.selfAid = selfAid
	    for kk=1,layerCount do
	        local layer = CCLayer:create()
	        layer:setContentSize(CCSizeMake(tvWidth, tvHeight))
	        layer:setAnchorPoint(ccp(0, 0))
            layer:setPosition(-9999, 0)
            
	        layer:setVisible(false)
	        self.tvBg:addChild(layer, 2)
			self.layerTb[kk] = layer

	        if kk==self.selectedTabIndex then
	            layer:setPositionX(0)
	            layer:setVisible(true)
			end

			local layerTv = nil
            if kk == 1 or kk == 2 then -- 伤害榜和回复榜
                local cellHeight = 95

				local function rewardTvCallBack(handler,fn,idx,cel)
                    if fn=="numberOfCellsInTableView" then
                        return self:getCellNum(kk)
					elseif fn=="tableCellSizeForIndex" then
						return CCSizeMake(tvWidth,cellHeight)
					elseif fn=="tableCellAtIndex" then
						local cell=CCTableViewCell:new()
                        cell:autorelease()

                        local cellIndex = idx + 1
                        local rankCfg
                        if kk == 1 then
                            rankCfg = vo.acCfg.killRankList[cellIndex]
                        elseif kk == 2 then
                            rankCfg = vo.acCfg.recoverRankList[cellIndex]
                        end

                        -- 标题
                        local titleBkgStr = "ac_wxtm_titleBg"..cellIndex..".png"
                        if cellIndex >= 4 then
                            titleBkgStr = "ac_wxtm_titleBg4.png"
                        end
                        -- 背景
                        local cellBkg = G_addScale9Sp(cell, ccp(10, cellHeight - 10), "ac_wxtm_taskCellBg.png", CCRect(10, 7, 1, 1), CCSizeMake(tvWidth- 20, cellHeight - 5), {anchorCcp=ccp(0, 1)})
                        local bkgW=G_getW(cellBkg)
                        local bkgH=G_getH(cellBkg)

                        if cellIndex < 4 then
                            local titleBkg = G_addSp(cellBkg, ccp(0, cellBkg:getContentSize().height), titleBkgStr, {anchorCcp=ccp(0, 1)})
                        end
                        local iconstr = "ac_wxtm_rank_icon4.png"
                        local rannkicon = G_addSp(cellBkg, ccp(50, cellBkg:getContentSize().height/ 2), iconstr, {anchorCcp=ccp(0.5, 0.5)})

                        local awardName
                        if rankCfg.rank[1] == rankCfg.rank[2] then
                            --awardName = getlocal("ac_wxtm_awardType"..cellIndex)..":"..getlocal("rankOne", {rankCfg.rank[1], rankCfg.rank[2]})
                            G_addWrapLb(rannkicon, ccp(rannkicon:getContentSize().width/2 + 40, rannkicon:getContentSize().height/2), rankCfg.rank[1], G_getLS(22,18), 90 , {anchorCcp=ccp(0.5,0.5)})
                        else
                            --awardName = getlocal("ac_wxtm_awardType"..cellIndex)..":"..getlocal("rankTwo", {rankCfg.rank[1], rankCfg.rank[2]})
                            local str =rankCfg.rank[1].."-"..rankCfg.rank[2]
                            if rankCfg.rank[2] == 99999 then
                                str = rankCfg.rank[1].."+"
                            end
                            G_addWrapLb(rannkicon, ccp(rannkicon:getContentSize().width/2 + 35, rannkicon:getContentSize().height/2), str,  G_getLS(22,18),110, {anchorCcp=ccp(0.5,0.5)})
                        end
                        if cellIndex == self:getCellNum(kk) then
                            awardName = getlocal("ac_wxtm_awardType"..cellIndex)..":"..getlocal("rankOne", {rankCfg.rank[1].."+"})
                        end
                        
                        if cellIndex == 1 then -- 小红花
                            --local firstFlag = G_addSp(titleBkg, ccp(5, G_getH(titleBkg)/2), "ac_wxtm_titleBg1_icon.png", {anchorCcp=ccp(0, 0.5)})
                          --  G_addWrapLb(titleBkg, ccp(firstFlag:getPositionX() + G_getW(firstFlag) + 5, firstFlag:getPositionY()), awardName, G_getLS(22,18),bkgW - (firstFlag:getPositionX() + G_getW(firstFlag) + 5) - 10 , {anchorCcp=ccp(0,0.5)})
                        else
                           -- G_addWrapLb(titleBkg, ccp(5, G_getH(titleBkg)/2), awardName, G_getLS(22,18),bkgW - 15 , {anchorCcp=ccp(0,0.5)})
                        end

                        -- 奖励
                        local award = FormatItem(rankCfg.r, true, true)
                        for j = 1, #award do
                            local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum)
                            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                            icon:setAnchorPoint(ccp(0, 0.5))
                            icon:setPosition(ccp(150 + (j - 1) * 90, bkgH/2))
                            cellBkg:addChild(icon, 1)
                            
                            local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
                            numLabel:setAnchorPoint(ccp(1, 0))
                            numLabel:setPosition(icon:getContentSize().width - 10, 5)
                            icon:addChild(numLabel, 1)
                        end
                        -- 按钮
                        if cellIndex ~= self:getCellNum(kk) then
                            local function getRankDetail()
                                acWxtmRankDetailDialog:showDialog(self.layerNum + 1, self.rankDataTb[kk], rankCfg.index, self.selectedTabIndex)
                            end
                            G_addBtn(cellBkg, self.layerNum+1, ccp(bkgW - 20, bkgH/2), "", "ac_wxtm_history.png", "ac_wxtm_history.png", getRankDetail, {touchNum=4, anchorCcp=ccp(1, 0.5)})
                        end
						return cell
					elseif fn=="ccTouchBegan" then
						return true
					elseif fn=="ccTouchMoved" then
					elseif fn=="ccTouchEnded"  then
					end
				end
				local hd1= LuaEventHandler:createHandler(rewardTvCallBack)
				layerTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(tvWidth, tvHeight - 60),nil)
				layerTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
				layerTv:setAnchorPoint(ccp(0,0))
				layerTv:setPosition(ccp(0, 0))
				layerTv:setMaxDisToBottomOrTop(80)
                layer:addChild(layerTv, 2)

            elseif kk == 3 then -- 军团贡献榜
				if selfAid == 0 then
					local function btnClick()
						if allianceVoApi:isHasAlliance()==false then
							local bid=1
							local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
							if buildVo and buildVo.level<4 then --指挥中心5级开放军团
								smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_6"),30)
							else
								-- self:close()
								G_closeAllCommonDialog()
								require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDialog"
								local td=allianceDialog:new(1,3)
								G_AllianceDialogTb[1]=td
								local tbArr={getlocal("alliance_list_scene_list"),getlocal("alliance_list_scene_create")}
								local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,3)
								sceneGame:addChild(dialog, 3)
							end
						end
					end
					G_addBtn(layer, self.layerNum, ccp(G_getW(layer)/2, tvHeight/2), getlocal("alliance_email_title3"), "ac_common_btn3.png", "ac_common_btn4.png", btnClick, {anchorCcp=ccp(0.5, 0.5), touchNum=5})
                else
                    local cellHeight = 85
					self.hasNoDataLb = G_addWrapLb(layer, ccp(G_getW(layer)/2, tvHeight/2), getlocal("serverWarLocal_noData"), fontSize, 400, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
					local function rankTvCallBack(handler,fn,idx,cel)
						if fn=="numberOfCellsInTableView" then
                            return SizeOfTable(self.rankDataTb[kk])
						elseif fn=="tableCellSizeForIndex" then
							return CCSizeMake(tvWidth, cellHeight)
						elseif fn=="tableCellAtIndex" then
							local cell=CCTableViewCell:new()
                            cell:autorelease()

                            local function cellClick1()
							end
							local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_wxtm_taskCellBg.png", CCRect(13, 13, 2, 2), cellClick1)
							backSprie:setContentSize(CCSizeMake(tvWidth - 20, cellHeight - 5))
							backSprie:setAnchorPoint(ccp(0, 1))
							backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
							cell:addChild(backSprie)
                            backSprie:setPosition(ccp(10, cellHeight))
							
							local centerX,centerY=backSprie:getContentSize().width/2,backSprie:getContentSize().height/2
							local rankData
							
							local rankStr="" -- 排名
							local headId = "" -- 头像
							local nameStr="" -- 姓名
							local valueStr="" -- 贡献值
							local playerIcon

							local selfRankNum = acWxtmVoApi:getSelfRankNum(self.rankDataTb[3]) -- 自己的排名
							-- if idx==0 then
							-- 	if selfRankNum == 0 then
							-- 		rankStr = getlocal("backstage30816")
							-- 	else
							-- 		rankStr = selfRankNum
							-- 	end
							-- 	nameStr=G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName())
							-- 	valueStr=0
							-- 	if #self.rankDataTb[3] > 0 then
							-- 		for i = 1, #self.rankDataTb[3] do
							-- 			if self.rankDataTb[3][i][1] == playerVoApi:getUid() then
							-- 				valueStr = self.rankDataTb[3][i][2]
							-- 				break
							-- 			end
							-- 		end
							-- 	end

							-- 	local photo,photoTs = playerVoApi:getPic(true)
							-- 	local photoBoxAdd = playerVoApi:getPicOther()
							-- 	local photoBox = photoBoxAdd[1]
							-- 	local photoAdd = photoBoxAdd[2]
							-- 	playerIcon = playerVoApi:getPhotoContainer(photo,photoBox,photoAdd,playerVoApi:getUid(),"changePicBgBox.png")
								
							-- else
								rankData=self.rankDataTb[3][idx+1]
								if rankData~=nil then
									rankStr=idx+1
									nameStr=rankData[3] or ""
									valueStr=rankData[2] or 0

									local uid = rankData[1] or 0
									headId = rankData[4] or playerVoApi:getDefaultPic(1) -- 头像
									local apic = rankData[5] or ""
									local bpic = rankData[6] or ""
									playerIcon = playerVoApi:getPlayerPhotoSpGroup(headId,{apic,bpic},"Icon_BG.png",nil,uid)
								end
							--end
							local rankBar -- 特殊的底框
							-- if idx == 0 then
							-- 	-- rankBar=CCSprite:createWithSpriteFrameName("acZlhk_my.png")
							-- 	-- rankBar:setScaleX(backSprie:getContentSize().width/rankBar:getContentSize().width)
							-- 	-- rankBar:setScaleY(backSprie:getContentSize().height/rankBar:getContentSize().height)
							-- 	-- rankBar:setAnchorPoint(ccp(0.5,0.5))
							-- 	-- rankBar:setPosition(ccp(centerX,centerY))
							-- 	-- backSprie:addChild(rankBar,1)
							-- else
								if tonumber(rankStr)==1 then
									rankBar=CCSprite:createWithSpriteFrameName("acZlhk_rank1.png")
								elseif tonumber(rankStr)==2 then
									rankBar=CCSprite:createWithSpriteFrameName("acZlhk_rank2.png")
								elseif tonumber(rankStr)==3 then
									rankBar=CCSprite:createWithSpriteFrameName("acZlhk_rank3.png")
								end
								if rankBar then
									rankBar:setAnchorPoint(ccp(0,0.5))
									rankBar:setPosition(ccp(0,centerY))
									backSprie:addChild(rankBar,1)
								end
							--end                            
                            local rankLabel = GetTTFLabelWrap(rankStr,G_getLS(20,14),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                            rankLabel:setPosition(centerX - 210,centerY)
                            cell:addChild(rankLabel,5)
                            
							local rankSp
							if tonumber(rankStr)==1 then
								rankSp=CCSprite:createWithSpriteFrameName("top1.png")
							elseif tonumber(rankStr)==2 then
								rankSp=CCSprite:createWithSpriteFrameName("top2.png")
							elseif tonumber(rankStr)==3 then
								rankSp=CCSprite:createWithSpriteFrameName("top3.png")
                            else
                                rankSp=CCSprite:createWithSpriteFrameName("ac_wxtm_rank_icon4.png") 
							end
							if rankSp then
								rankSp:setAnchorPoint(ccp(0.5,0.5))
								rankSp:setPosition(ccp(centerX - 220,centerY))
								backSprie:addChild(rankSp,3)
                                if  tonumber(rankStr) ~= nil and tonumber(rankStr) <=3 then
								    rankLabel:setVisible(false)
                                end
							end
					
							-- 头像
							if playerIcon then
								playerIcon:setPosition(centerX - 100,centerY)
								backSprie:addChild(playerIcon,2)
								playerIcon:setScale(65/playerIcon:getContentSize().height)
							end

							local nameLabel=GetTTFLabel(nameStr,fontSize)
							nameLabel:setAnchorPoint(ccp(0.5,0.5))
							nameLabel:setPosition(centerX,centerY)
							backSprie:addChild(nameLabel,2)
					
							local valueLabel=GetTTFLabel(FormatNumber(valueStr),fontSize)
							valueLabel:setAnchorPoint(ccp(0.5,0.5))
							valueLabel:setPosition(centerX+210,centerY)
							backSprie:addChild(valueLabel,2)

							return cell
						elseif fn=="ccTouchBegan" then
							return true
						elseif fn=="ccTouchMoved" then
						elseif fn=="ccTouchEnded"  then
						end
					end
					local hd1= LuaEventHandler:createHandler(rankTvCallBack)
					layerTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(tvWidth,tvHeight - 260),nil)
					layerTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
                    layerTv:setAnchorPoint(ccp(0,0))
                    layerTv:setPosition(ccp(0, 140))
					layerTv:setMaxDisToBottomOrTop(80)
                    layer:addChild(layerTv,2)
				end

			end
	        self.contentTvTb[kk] = layerTv
	    end
	else
        if self.contentTvTb then
			for k,v in pairs(self.contentTvTb) do
				if k == 1 and v then
					local recordPoint = v:getRecordPoint()
					v:reloadData()
					v:recoverToRecordPoint(recordPoint)
				else
					v:reloadData()
				end
			end
		end
	end
end

function acWxtmTab3:refreshPageSign(idx)
    for k, v in pairs(self.pageBtnCur) do
        v:setVisible(false)
    end
    self.pageBtnCur[idx]:setVisible(true)
    
    if(idx == 1)then
        self.arrow1:setVisible(false)
    else
        self.arrow1:setVisible(true)
    end
    
    local vo = acWxtmVoApi:getAcVo()
    if(idx >= vo.acCfg.days)then
        self.arrow2:setVisible(false)
    else
        self.arrow2:setVisible(true)
    end

    -- 处理数据
    self.rankDataTb[1] = {} -- 伤害榜
    self.rankDataTb[2] = {}-- 回复榜
    self.rankDataTb[3] = {} -- 军团贡献榜
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wxtm then
            acWxtmVoApi:updateData(sData.data.wxtm)
            self.tickNum = 0
            self.rankDataTb[1] = sData.data.wxtm.decRank
            self.rankDataTb[2] = sData.data.wxtm.recRank
            self.rankDataTb[3] = sData.data.wxtm.aRank
            self:initRankContent()
            self:refreshBottom(idx)
            self:addPersionRank()
        end
    end
    socketHelper:wxtm_rank(idx, realSwitchSubTab)
end

function acWxtmTab3:initPage(parent, i)
end

-- 获取排行榜cell数量
function acWxtmTab3:getCellNum(type)
    local vo = acWxtmVoApi:getAcVo()
    local cellNum = 0
    local acCfg = vo.acCfg
    if type == 1 then -- 伤害
        cellNum = #(acCfg.killRankList)
    elseif type == 2 then -- 回复
        cellNum = #(acCfg.recoverRankList)
    end
    return cellNum
end

function acWxtmTab3:refreshBottom(idx)
    if idx == nil then
        idx = self.curIdx
    end
    local vo = acWxtmVoApi:getAcVo()
    local hasDrawn = acWxtmVoApi:hasDrawnRank(idx, self.selectedTabIndex) -- 第几个page 和 类型
    local canReward = acWxtmVoApi:checkCanGetRankReward(idx, self.selectedTabIndex)
    local btnStr = getlocal("daily_scene_get")
    if hasDrawn then
        btnStr = getlocal("activity_hadReward")
    end

    local rewardBtnLabel = tolua.cast(self.btnReward:getChildByTag(1000),"CCLabelTTF")
    rewardBtnLabel:setString(btnStr)

    if hasDrawn or canReward == false or acWxtmVoApi:checkRankRewardInTime(idx) == false then
        self.btnReward:setEnabled(false)
        self.pageBtn_canGet[idx]:setVisible(false)
    else
        self.btnReward:setEnabled(true)
        self.pageBtn_canGet[idx]:setVisible(true)
    end

    if self.selectedTabIndex == 3 then -- 第三个排行榜没奖励
        self.btnReward:setEnabled(false)
        self.btnReward:setVisible(false)
        self.hurtLb:setString("  ")
        self.rewardLb:setString("  ")
    elseif self.selfAid == 0 then
        self.btnReward:setEnabled(false)
        self.btnReward:setVisible(true)
        self.hurtLb:setString("  ")
        self.rewardLb:setString(getlocal("backstage8012"))
    else
        -- 文字
        local hurtLbStr = getlocal("ac_wxtm_lb"..(12 + self.selectedTabIndex),{FormatNumber(vo.ainfo.point[idx][self.selectedTabIndex])})
        self.hurtLb:setString(hurtLbStr)
        self.btnReward:setVisible(true)
        local awardType = acWxtmVoApi:getSelfRankAwardType(idx, self.rankDataTb[self.selectedTabIndex], self.selectedTabIndex) or 0 -- 当前的奖励阶段
        -- local awardType = 0
        local awardTypeStr = ""
        if awardType == 0 then
            awardTypeStr = getlocal("dimensionalWar_out_of_rank")
        else
            awardTypeStr = getlocal("ac_wxtm_lb10", {getlocal("ac_wxtm_awardType"..awardType)})
        end
        self.rewardLb:setString(awardTypeStr)
    end

    if self.hasNoDataLb and self.selfAid == 0 then
        self.hasNoDataLb:setVisible(true)
    elseif self.hasNoDataLb then
        self.hasNoDataLb:setVisible(false)
    end

end

function acWxtmTab3:tick()
    if self.tickNum and self.btnRefresh then
        if acWxtmVoApi:isOver()==false then
            self.tickNum = self.tickNum + 1
            if self.tickNum>5 then
                self.btnRefresh:setEnabled(true)
            else
                self.btnRefresh:setEnabled(false)
            end
        else
            self.btnRefresh:setEnabled(false)
        end
    end
end

function acWxtmTab3:addPersionRank()
    if self.rankSprie == nil then
        self.rankSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_wxtm_taskCellBg_2.png", CCRect(13, 13, 2, 2), function()end)
        self.rankSprie:setContentSize(CCSizeMake(620, 75))
        self.rankSprie:setAnchorPoint(ccp(0.5, 0))
        self.rankSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        self.bgLayer:addChild(self.rankSprie)
        self.rankSprie:setPosition(ccp(self.bgSize.width /2, self.centerBgSize.height -50))
    
        local centerX,centerY=self.rankSprie:getContentSize().width/2,self.rankSprie:getContentSize().height/2
        local rankData
        local fontSize = G_getLS(20,18)
        local rankStr="" -- 排名
        local headId = "" -- 头像
        local nameStr="" -- 姓名
        local valueStr="" -- 贡献值
        local playerIcon
    
        local selfRankNum = acWxtmVoApi:getSelfRankNum(self.rankDataTb[3]) -- 自己的排名
    
    
        if selfRankNum == 0 then
             rankStr = getlocal("backstage30816")
         else
             rankStr = selfRankNum
         end
        nameStr=G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName())
         valueStr=0
         if #self.rankDataTb[3] > 0 then
            for i = 1, #self.rankDataTb[3] do
                if self.rankDataTb[3][i][1] == playerVoApi:getUid() then
                    valueStr = self.rankDataTb[3][i][2]
                    break
                end
            end
        end
    
        local photo,photoTs = playerVoApi:getPic(true)
        local photoBoxAdd = playerVoApi:getPicOther()
        local photoBox = photoBoxAdd[1]
        local photoAdd = photoBoxAdd[2]
        playerIcon = playerVoApi:getPhotoContainer(photo,photoBox,photoAdd,playerVoApi:getUid(),"changePicBgBox.png")
                              
        self.rankLabel = GetTTFLabelWrap(rankStr,G_getLS(20,14),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        self.rankLabel:setPosition(centerX - 210,centerY)
        self.rankSprie:addChild(self.rankLabel,5)
        if playerIcon then
            playerIcon:setPosition(centerX - 100,centerY)
            self.rankSprie:addChild(playerIcon,2)
            playerIcon:setScale(65/playerIcon:getContentSize().height)
        end
    
        local nameLabel=GetTTFLabel(nameStr,fontSize)
        nameLabel:setAnchorPoint(ccp(0.5,0.5))
        nameLabel:setPosition(centerX,centerY)
        self.rankSprie:addChild(nameLabel,2)
    
        self.valueLabel=GetTTFLabel(FormatNumber(valueStr),fontSize)
        self.valueLabel:setAnchorPoint(ccp(0.5,0.5))
        self.valueLabel:setPosition(centerX+210,centerY)
        self.rankSprie:addChild(self.valueLabel,2)
        self.rankSprie:setVisible(false)
    else
        local rankStr = ""
        local selfRankNum = acWxtmVoApi:getSelfRankNum(self.rankDataTb[3]) -- 自己的排名
        if selfRankNum == 0 then
            rankStr = getlocal("backstage30816")
        else
            rankStr = selfRankNum
        end
        if self.rankLabel and tolua.cast(self.rankLabel, "CCLabelTTF") then
            self.rankLabel:setString(rankStr)
        end
        local valueStr="" -- 贡献值
        valueStr=0
         if #self.rankDataTb[3] > 0 then
            for i = 1, #self.rankDataTb[3] do
                if self.rankDataTb[3][i][1] == playerVoApi:getUid() then
                    valueStr = self.rankDataTb[3][i][2]
                    break
                end
            end
        end
        if self.valueLabel and tolua.cast(self.valueLabel, "CCLabelTTF") then
            self.valueLabel:setString(valueStr)
        end

    end
end

function acWxtmTab3:dispose()

    for k=1,self.allTabNum do
        if self.layerTb[k]~=nil then
            self.contentTvTb[k] = nil
            self.layerTb[k] = nil
        end
    end

    self.allTabs = nil
    self.allTabNum = nil

    self.rankDataTb = nil
    self.layerTb = nil
    self.contentTvTb = nil
    self.selectedTabIndex = nil
    self.selfAid = nil
    self.rankSprie = nil
    self.rankLabel = nil
    self.valueLabel = nil
    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.parent = nil
    self.bgSize = nil
    self.centerBgSize = nil
    self.layerNum = nil
    self.isMoved = nil
    self.tv = nil
    self = nil

    spriteController:removePlist("public/acZlhk/acZlhkImages.plist")
    spriteController:removeTexture("public/acZlhk/acZlhkImages.pvr.ccz")
end