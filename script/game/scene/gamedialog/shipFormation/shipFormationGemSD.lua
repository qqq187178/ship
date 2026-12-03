shipFormationGemSD=newSmallDialog:new()

function shipFormationGemSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 722
    nc.needRefresh = true
    self.bkg = "newUI_bkg26.png"
    self.closeBtnPic = "newUI_closeBtn4.png"
    self.selectArr = {}
    self.selectIndex = nil
    self.bgRect = CCRect(268, 50, 1, 1)
	return nc
end

function shipFormationGemSD:initOtherParams(params)
    self.pointId = params.pointId
    self.shipId = params.shipId
    self.planId = params.planId
end

function shipFormationGemSD:initContent()
    local mW,mH = self.dialogWidth,self.dialogHeight
    self.contentbg = G_addSp(self.bgLayer,ccp(mW / 2,mH - 46),"ship_fm_jhbs_zs.png",{anchorCcp = ccp(0.5,1)})
    local arrow = G_addSp(self.bgLayer,ccp(mW / 2,mH - 130),"newUI_arrow2.png",{anchorCcp = ccp(0.5,0.5)})
    
    self.leftNode = G_addSp(self.bgLayer,ccp(134,mH - 130),"iconBg_blue.png",{anchorCcp=ccp(0.5,0.5)})
    self.rightNode = G_addSp(self.bgLayer,ccp(405,mH - 130),"iconBg_blue.png",{anchorCcp=ccp(0.5,0.5)})

    local state,gemId = shipFormationVoApi:checkPointActive(self.shipId,self.planId,self.pointId)
    if gemId then
        --左边
        local gdata = shipFormationVoApi:getGemData(gemId)
        local lItem = shipFormationVoApi:createGemIcon(gdata,self.leftNode,getCenterPoint(self.leftNode),{layerNum = self.layerNum})
        local ltime = G_addWrapLb(self.bgLayer,ccp(G_getPx(self.leftNode),mH - 198),"耐久：30:30:30",G_getLS(18,16),G_SW, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
        self.gemTime1 = ltime
        self.gdata1 = gdata
        local timeTickStr,nowDay = shipFormationVoApi:getGemTime(gdata)
        self.gemTime1:setString(timeTickStr)
    end
    --高150
    local lbg = G_addSp(self.bgLayer,ccp(134,mH - 297),"ship_fm_qhxg_f.png",{anchorCcp = ccp(0.5,0.5)})
    local ltitle = G_addWrapLb(lbg,ccp(10,G_getH(lbg) - 24),getlocal("ship_formation_attr_title2"),G_getLS(18,16),220, {anchorCcp=ccp(0,0.5), lbType="left", childNum=1})
    -- local ltext = G_addWrapLb(lbg,ccp(G_getPx(ltitle),G_getPy(ltitle) - 24),getlocal("alliance_info_content"),G_getLS(16,16),210, {anchorCcp=ccp(0,1), lbType="left", childNum=1})
    local str = getlocal("alliance_info_content")
    local color = G_ColorWhite
    if gemId then
        str,color = shipFormationVoApi:getAttrDesc(self.shipId,self.planId,self.pointId,2)
    end
    local ltext = G_addLabelView(lbg, self.layerNum, ccp(G_getPx(ltitle),G_getPy(ltitle) - 24 - 100), CCSizeMake(200, 100), str, {verticalTextAlignment = kCCVerticalTextAlignmentTop, anchorCcp = ccp(0,1), fontsize=G_getLS(18,16), fColor=color, childNum=3})

    -- --右边
    local rtime = G_addWrapLb(self.bgLayer,ccp(G_getPx(self.rightNode),mH - 198),"",G_getLS(18,16),G_SW, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
    local rbg = G_addSp(self.bgLayer,ccp(407,mH - 297),"ship_fm_qhxg_f.png",{anchorCcp = ccp(0.5,0.5)})
    -- local rtitle = G_addWrapLb(rbg,ccp(10,G_getH(rbg) - 24),getlocal("ship_formation_attr_title2"),G_getLS(18,16),220, {anchorCcp=ccp(0,0.5), lbType="left", childNum=1})
    -- local rtext = G_addWrapLb(rbg,ccp(G_getPx(rtitle),G_getPy(rtitle) - 24),getlocal("alliance_info_content"),G_getLS(16,16),210, {anchorCcp=ccp(0,1), lbType="left", childNum=1})
    self.rbg = rbg
    self.gemTime2 = rtime
    self:createRightDesc(getlocal("alliance_info_content"),G_ColorWhite)

    local noTips = G_addWrapLb(self.bgLayer,ccp(self.dialogWidth / 2,211),getlocal("ship_fm_no_gemTips"),G_getLS(20,18),self.dialogWidth, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=5})


    --列表底图 ship_fm_jhbs_f
    local mbg =G_addScale9Sp(self.bgLayer, ccp(mW / 2,101), "ship_fm_jhbs_f.png", CCRect(40,40,1,1), CCSizeMake(512,239), {anchorCcp=ccp(0.5,0),} )

    --宝石列表
    local isActive = shipFormationVoApi:planIsActive(self.shipId,self.planId)
    if isActive then
        self.bagData = shipFormationVoApi:getGemList(true)
    else
        self.bagData = shipFormationVoApi:getCurPlanGemList(self.shipId,self.planId,true)
    end

    noTips:setVisible(SizeOfTable(self.bagData) == 0)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(512,221),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,101))
    self.bgLayer:addChild(self.tv,1)

    --遮罩 防止点穿
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(512,1136))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    topForbidSp:setAnchorPoint(ccp(0,1))
    topForbidSp:setPosition(ccp(0,101))
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)


    local topForbidSp1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp1:setContentSize(CCSizeMake(512,1136))
    topForbidSp1:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    topForbidSp1:setAnchorPoint(ccp(0,0))
    topForbidSp1:setPosition(ccp(0,221 + 101))
    topForbidSp1:setVisible(false)
    self.bgLayer:addChild(topForbidSp1)

    local function clickBtn()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.selectIndex == nil then
            G_showTipsDialog(getlocal("ship_formation_xq_tips"))
            do return end
        end
        
        local key = "i" .. self.selectIndex
        local gdata = shipFormationVoApi:getGemData(key)
        local a,b,timeStr = shipFormationVoApi:getGemTime(gdata)
		if timeStr == "00:00:00" then --已经到期 backstage38014
			G_showTipsDialog(getlocal("backstage38014"))
            do return end
		end
       
        local buyCall = function()
            local key = "i" .. self.selectIndex
            local gdata = shipFormationVoApi:getGemData(key)
            local function socketCallback(fn, data)
                self:close()
            end
            shipFormationVoApi:shipFormationOperation(self.shipId,self.planId,self.pointId,key,socketCallback)
        end
        smallDialog:showSureAndCancle("graybg", 
        CCSizeMake(550, 400), CCRect(0, 0, 400, 350), 
        CCRect(168, 86, 10, 10), buyCall, 
        getlocal("dialog_title_prompt"),  
        getlocal("shipformation_gh_gem_tips"), nil, self.layerNum + 1, nil, nil,nil)
    end
    --更换按钮
    local btn3 = G_addBtn(self.bgLayer,self.layerNum,ccp(mW / 2,27),getlocal("armorMatrix_change"),"newUI_btn5.png","newUI_btn5.png",clickBtn,{touchNum = 5,anchorCcp = ccp(0.5,0)})
end

function shipFormationGemSD:eventHandler(handler,fn,idx,cel)
    local width = 512
    local height = 108
    local size = CCSizeMake(width,height)
    if fn=="numberOfCellsInTableView" then
        if(next(self.bagData)==nil)then
            return 0
        end
        return #self.bagData
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=size
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local cellNode
        local itemW1 = 90
        local midW1 = 8
        local sx = 15
        local cellData = self.bagData[idx + 1]
        if cellData then
            local posXTb = G_getIconSequencePosx(1,itemW1 + midW1,sx + itemW1 / 2,SizeOfTable(cellData))
            local function cellClick(t1,t2,tag)
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==true then
                    do return end
                end
                if self.selectIndex == tag then
                    return
                end
                self.selectIndex = tag
                self:updateView()
            end 
            for key, value in pairs(cellData) do
                local rItem = shipFormationVoApi:createGemIcon(value,cell,ccp(posXTb[key],height / 2),{layerNum = self.layerNum,scale = 0.9})
                local tag = tonumber(string.match(value[5], "%d+"))
                local sel = G_addSp(rItem,getCenterPoint(rItem),"ship_fm_gem_s.png",{opacity = 0,scale = 1.1,layerNum = self.layerNum,tag = tag,callFun = cellClick,anchorCcp = ccp(0.5,0.5)})
                self.selectArr[tag] = sel
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function shipFormationGemSD:updateView()
    for key, value in pairs(self.selectArr) do
        value:setOpacity(key == self.selectIndex and 255 or 0)
    end

    if self.rightNode then
        self.rightNode:removeAllChildrenWithCleanup(true)
        local gdata = shipFormationVoApi:getGemData("i" .. self.selectIndex)
        shipFormationVoApi:createGemIcon(gdata,self.rightNode,getCenterPoint(self.rightNode),{layerNum = self.layerNum})
        self.gdata2 = gdata
        local timeTickStr,nowDay = shipFormationVoApi:getGemTime(self.gdata2)
        self.gemTime2:setString(timeTickStr)
        local str1,color1 = shipFormationVoApi:getAttrDesc(self.shipId,self.planId,self.pointId,2,self.gdata2[2])
        -- self.rtext:setString(str1)
        -- self.rtext:setColor(color1)
        self:createRightDesc(str1,color1)
    end
end

function shipFormationGemSD:createRightDesc(str,color)
    if self.rbg then
        self.rbg:removeAllChildrenWithCleanup(true)
    end
    local rtitle = G_addWrapLb(self.rbg,ccp(10,G_getH(self.rbg) - 24),getlocal("ship_formation_attr_title2"),G_getLS(18,16),220, {anchorCcp=ccp(0,0.5), lbType="left", childNum=1})
    local rtext = G_addLabelView(self.rbg, self.layerNum, ccp(G_getPx(rtitle),G_getPy(rtitle) - 24 - 100), CCSizeMake(200, 100), str, {verticalTextAlignment = kCCVerticalTextAlignmentTop, anchorCcp = ccp(0,1), fontsize=G_getLS(18,16), fColor=color, childNum=3})
end

function shipFormationGemSD:tick()
    if self.needRefresh == true then
        if self.gdata1 and self.gemTime1 and tolua.cast(self.gemTime1, "CCLabelTTF") then
            local timeTickStr,nowDay = shipFormationVoApi:getGemTime(self.gdata1)
            if nowDay > 0 then
                self.gemTime1:setString(timeTickStr)
            end
        end
        if self.gdata2 and self.gemTime2 and tolua.cast(self.gemTime2, "CCLabelTTF") then
            local timeTickStr,nowDay = shipFormationVoApi:getGemTime(self.gdata2)
            if nowDay > 0 then
                self.gemTime2:setString(timeTickStr)
            end
        end
    end
end

function shipFormationGemSD:dispose()
    self.needRefresh = false
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end





