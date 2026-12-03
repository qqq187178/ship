-- 科技展示界面 add by wangdongqi [2022/02/24]
tenderTechShowSmallDialog = smallDialog:new()

function tenderTechShowSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
	return nc
end

function tenderTechShowSmallDialog:init(layerNum)
    self.layerNum = layerNum
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(530, 560)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",touchLuaSpr,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width - 20,self.bgSize.height - 10))
    dialogBg:addChild(closeBtn)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("tenderTech_tech_title"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
   
    G_addWrapLb(self.bgLayer, ccp(30, self.bgLayer:getContentSize().height - 70),getlocal("tenderTech_buff_total",{tenderTechVoApi:getAllTechTotalLV()}), G_getLS(20,16), 0, {anchorCcp=ccp(0,0.5), childNum=1})
   
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(520, 450),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(5,20))
    self.bgLayer:addChild(self.tv,5)
end

function tenderTechShowSmallDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(tenderTechVoApi.techCfg.buffList)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(520, 140)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backBg =LuaCCScale9Sprite:createWithSpriteFrameName("tenderTech_show_cellbg.png",CCRect(14, 14, 1, 1),function()end)
        backBg:setContentSize(CCSizeMake(516, 135))
        backBg:setPosition(ccp(520 / 2 , 70));
        cell:addChild(backBg)

        local titlebg =LuaCCScale9Sprite:createWithSpriteFrameName("tenderTech_show_title.png",CCRect(32, 14, 1, 1),function()end)
        titlebg:setContentSize(CCSizeMake(300, 28))
        titlebg:setPosition(ccp(520 / 2 , 121));
        backBg:addChild(titlebg)
        local tiplb = G_addWrapLb(titlebg, ccp(G_getW(titlebg)/2, G_getH(titlebg)/2),getlocal("tenderTech_buff_"..(idx+1)), G_getLS(20,16), 250, {anchorCcp=ccp(0.5,0.5), childNum=1})
        tiplb:setHorizontalAlignment(kCCTextAlignmentCenter)

        local buffbg = G_addSp(backBg, ccp(80, G_getH(backBg)/2), "tenderTech_propbg.png", { anchorCcp=ccp(0.5,0.5)})
        local bufficon = G_addSp(backBg, ccp(80, G_getH(backBg)/2), "tenderTech_star_"..(idx+1)..".png", { anchorCcp=ccp(0.5,0.5)})
        local bufflv = G_addWrapLb(backBg, ccp(180, G_getH(backBg)/2 + 10), "LV."..(tenderTechVoApi.techCfg.buffList[idx+1].totalLv), G_getLS(20,20), 0, {anchorCcp=ccp(0,0.5), childNum=1})
       
        local totallv =  tenderTechVoApi:getAllTechTotalLV()
        local buffllockstr = "tenderTech_buff_unlock"
        if totallv >= tenderTechVoApi.techCfg.buffList[idx+1].totalLv then
            buffllockstr = "tenderTech_buff_lock"
        end
        local buffloclLb = G_addWrapLb(backBg, ccp(180 + bufflv:getContentSize().width + 10, G_getH(backBg)/2 + 10), getlocal(buffllockstr), G_getLS(20,16), 0, {anchorCcp=ccp(0,0.5), childNum=1})
        
        local buffDes = G_addWrapLb(backBg, ccp(180 , G_getH(backBg)/2 - 20), getlocal("tenderTech_buff_des_"..(idx+1),{(tenderTechVoApi.techCfg.buffList[idx+1].value *100)}), G_getLS(20,16), 330, {anchorCcp=ccp(0,0.5), childNum=1})
        if totallv < tenderTechVoApi.techCfg.buffList[idx+1].totalLv then
            buffbg:setColor(G_ColorGray)
            bufficon:setColor(G_ColorGray)
            bufflv:setColor(G_ColorGray)
            buffDes:setColor(G_ColorGray)
            buffloclLb:setColor(ccc3(249, 78, 65))
        else
            buffloclLb:setColor(ccc3(75, 226, 125))
        end
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function tenderTechShowSmallDialog:dispose()
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
	self = nil
end