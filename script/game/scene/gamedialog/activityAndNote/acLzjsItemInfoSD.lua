-- 龙舟竞赛 道具信息弹板
acLzjsItemInfoSD=newSmallDialog:new()

function acLzjsItemInfoSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acLzjsItemInfoSD:initContent()    
    self.itemCfg = self.dataTb.cfgInfo
    self.itemInfo = self.dataTb.itemInfo
    local rpKey = self.itemCfg.rPool
    local rewardCfg = acLzjsVoApi:getAcCfg(rpKey)
    self.rewardList1 = FormatItem(rewardCfg,nil,true)
    self.cellHight = 120

    self:initMainInfo()
end

function acLzjsItemInfoSD:initMainInfo()
    local lbX = 10
    local lbW = self.dialogWidth - 20
    -- 道具使用效果描述
    -- local decKey = "ac_lzjs_lb_useDesc_"..self.itemInfo.key
    local itemDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-50), getlocal(self.itemInfo.desc, self.itemCfg.value), G_getLS(20,18), lbW, {lbType="center",anchorCcp=ccp(0.5, 1), fColor=G_subTitleColor})
    
    -- 随机奖励展示
    local blackBgPosY = 20
    local blackBgHeight = itemDescLb:getPositionY()-G_getH(itemDescLb)-5-blackBgPosY
    local blackBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, blackBgPosY), "newUI_bkg6.png", CCRect(15,15,1,1), CCSizeMake(self.dialogWidth-10, blackBgHeight), {anchorCcp=ccp(0.5, 0), childNum=1})
    local titleBg=G_addSp(blackBg, ccp(G_getW(blackBg)*0.5, G_getH(blackBg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    local titleLb=G_addLb(titleBg, ccp(G_getW(titleBg)*0.5, G_getH(titleBg)*0.5), getlocal("ac_lzjs_lb_useDesc"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_getW(blackBg)-6,G_getH(blackBg)-10-G_getH(titleBg)-5),nil)
    self.tv1:setPosition(ccp(3,5))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    blackBg:addChild(self.tv1,1)
end

function acLzjsItemInfoSD:eventHandler1(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.rewardList1)/2)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.bgLayer:getContentSize().width - 20,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function showInfo()
            if self.tv1:getScrollEnable()==true and self.tv1:getIsScrolled()==false then
                return true
            end
            return false
        end

        local iconWidth = 90
        for i=1,2 do
            local numIndex = idx*2+i
            if self.rewardList1[numIndex] then
                local addH = (i-1)*265
                -- G_dayin(self.rewardList1[numIndex])
                local icon,iconScale = G_getItemIcon(self.rewardList1[numIndex],iconWidth,true,self.layerNum,showInfo)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setPosition(10+addH+iconWidth/2,self.cellHight/2)
                cell:addChild(icon)

                local nameLbX = icon:getPositionX() + (iconWidth/2) + 10
                local name = GetTTFLabelWrap(self.rewardList1[numIndex].name,strSize2,CCSizeMake(155,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                name:setAnchorPoint(ccp(0,1))
                name:setPosition(nameLbX,icon:getPositionY()+iconWidth*0.5-5+G_getLS(0,10))
                cell:addChild(name)
                local numLb = GetTTFLabel("x"..FormatNumber(self.rewardList1[numIndex].num),G_getLS(22,18))
                numLb:setAnchorPoint(ccp(0,1))
                numLb:setPosition(nameLbX, self.cellHight/2-15)
                cell:addChild(numLb)
            end
        end    
        
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acLzjsItemInfoSD:dispose(key)
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
