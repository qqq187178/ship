shipFormationAttrSD=newSmallDialog:new()

function shipFormationAttrSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 536
    nc.dialogHeight = 584
    self.pointAttrData = {}
    nc.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {nc.dialogHeight - 50, 15}, 8}
	return nc
end

function shipFormationAttrSD:initOtherParams(params)
    self.shipId = params.shipId
    self.planId = params.planId
end

function shipFormationAttrSD:initContent()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local tvH = self.dialogHeight - 50
    self.pointAttrData = self.dataTb
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH - 15),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    self.tv:setPosition(ccp(0,15))
    self.bgLayer:addChild(self.tv)

    if SizeOfTable(self.pointAttrData) == 0 then
        G_addWrapLb(self.bgLayer, getCenterPoint(self.bgLayer),getlocal("ship_formation_attr_tips2"),G_getLS(20,18),G_SW,{anchorCcp=ccp(0.5,0.5),lbType = "center"})
    end

end

function shipFormationAttrSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if(next(self.pointAttrData)==nil)then
            return 0
        end
        return #self.pointAttrData
    elseif fn=="tableCellSizeForIndex" then
        local height = self:getTempSize(idx + 1)
        return  CCSizeMake(524,height)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local index = idx + 1 
        local bgWidth = 524
        local cellData = self.pointAttrData[index]
        if cellData then
            local bH = self:getTempSize(index) - 4
            local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2),function()end)
            bkg:setAnchorPoint(ccp(0.5, 0.5))
            bkg:setContentSize(CCSize(bgWidth,bH))
            bkg:setPosition(ccp(self.dialogWidth / 2,bH / 2))
            local bW,bH,bX,By = G_getW(bkg),G_getH(bkg),G_getPx(bkg),G_getPy(bkg)
            local tif = LuaCCScale9Sprite:createWithSpriteFrameName("ac_ftyx_fsc9.png", CCRect(32.5, 10, 1, 10),function()end)
            tif:setAnchorPoint(ccp(0.5,1))
            tif:setPosition(bW / 2,bH)
            tif:setContentSize(CCSize(260,28))
            bkg:addChild(tif)
            cell:addChild(bkg)
            --"ship_formation_point_title_"
            local able = true
            local offsetY = 50
            local str1,color1 = shipFormationVoApi:getAttrDesc(self.shipId,self.planId,cellData,1)
            local str2,color2 = shipFormationVoApi:getAttrDesc(self.shipId,self.planId,cellData,2)
            local state,gemId = shipFormationVoApi:checkPointActive(self.shipId,self.planId,cellData)
            if str2 == "" or not gemId then --没有镶嵌宝石或不能镶嵌宝石
                able = false
            end

            local title= G_addWrapLb(tif, getCenterPoint(tif),getlocal("ship_formation_point_title_" .. cellData),G_getLS(18,16),G_SW,{anchorCcp=ccp(0.5,0.5),lbType = "center"})
            
            local title1 = G_addWrapLb(bkg,ccp(150,G_getH(bkg) -offsetY),getlocal("ship_formation_attr_title3"),G_getLS(18,16),180, {fColor=ccc3(183, 247, 255), anchorCcp=ccp(1,1), lbType="right", childNum=1})
    
            local text1 = G_addWrapLb(bkg,ccp(G_getPx(title1) + 5,G_getPy(title1)),str1,G_getLS(18,16),315, {anchorCcp=ccp(0,1), lbType="left", childNum=1})
            
            local title2 = G_addWrapLb(bkg,ccp(G_getPx(title1),G_getPy(text1)- G_getH(text1) - 10),getlocal("ship_formation_attr_title4"),G_getLS(18,16),180, {fColor=ccc3(255, 227, 122),anchorCcp=ccp(1,1), lbType="right", childNum=1})
        
            local text2 = G_addWrapLb(bkg,ccp(G_getPx(text1),G_getPy(title2)),str2,G_getLS(18,16),315, {anchorCcp=ccp(0,1), lbType="left", childNum=1})
            
            text1:setColor(color1)
            text2:setColor(color2)
            title2:setVisible(able)
            text2:setVisible(able)
            return cell
        end
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function shipFormationAttrSD:getTempSize(index)
    local height = 172
    local offsetY = 80  --顶部距离 + 间距
    local cellData = self.pointAttrData[index]
    if cellData then
        local str1,color1 = shipFormationVoApi:getAttrDesc(self.shipId,self.planId,cellData,1)
        local str2,color2 = shipFormationVoApi:getAttrDesc(self.shipId,self.planId,cellData,2)
        local text1 = GetTTFLabelWrap(str1,G_getLS(18,16),CCSizeMake(315,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,nil)
        local text2 = GetTTFLabelWrap(str2,G_getLS(18,16),CCSizeMake(315,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,nil)
        local H = G_getH(text1) + G_getH(text2) + offsetY
        if H > height then
            height = H 
        end
    end
    return height
end


function shipFormationAttrSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end





