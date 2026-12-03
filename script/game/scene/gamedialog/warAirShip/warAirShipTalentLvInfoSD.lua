--战争飞艇天赋技能等级详情界面
warAirShipTalentLvInfoSD=smallDialog:new()

function warAirShipTalentLvInfoSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function warAirShipTalentLvInfoSD:init(layerNum, talentSkillId, talentLv, isHx)
    self.isTouch=nil

    self.layerNum=layerNum
    self.talentSkillId=talentSkillId
    self.talentLv=talentLv
    self.isHx = isHx

    self.thisW=540
	self.thisH=660

    local function nilFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.thisW,self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    local function close()
        self:close()
    end

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-closeBtnItem:getContentSize().width-12,self.thisH-closeBtnItem:getContentSize().height-8))
    self.bgLayer:addChild(self.closeBtn)
    
    -- 标题
    local titleLb=GetTTFLabel(getlocal("skill_detail_title"),G_t4)
    titleLb:setPosition(ccp(self.thisW/2,self.thisH - 10 - titleLb:getContentSize().height/2))
    dialogBg:addChild(titleLb,1)

    self:initSkillDetail()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))

    return self.dialogLayer
end

function warAirShipTalentLvInfoSD:initSkillDetail()
    local skillCfg = warAirShipVoApi:getCfg("talent")[self.talentSkillId]
    local fontSize=20
    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    tvBg:setContentSize(CCSizeMake(self.thisW-10,self.thisH-75))
    tvBg:setAnchorPoint(ccp(0.5,1))
    tvBg:setPosition(self.thisW/2,self.thisH-50)
    tvBg:setOpacity(0)
    self.bgLayer:addChild(tvBg)


    local tvTitleBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    tvTitleBg:setContentSize(CCSizeMake(tvBg:getContentSize().width,55))
    tvTitleBg:setAnchorPoint(ccp(0.5,1))
    tvTitleBg:setPosition(tvBg:getContentSize().width/2,tvBg:getContentSize().height)
    tvTitleBg:setOpacity(0)
    tvBg:addChild(tvTitleBg)

    -- 属性的数据
    local titleTb, valueTb
    if self.isHx == true then
        titleTb, valueTb = warAirShipStrengApi:getHXLvInfoData(self.talentSkillId)
    else
        titleTb, valueTb = warAirShipStrengApi:getTFLvInfoData(self.talentSkillId)
    end
    local columnNum, rowNum = SizeOfTable(titleTb), SizeOfTable(valueTb)
    local columnW = self.thisW/columnNum
    
    -- 属性标题
    local titleLbY= G_getH(tvTitleBg)/2
    local titleColor = G_subTitleColor
    for i = 1, columnNum, 1 do
        local lbX = columnW/2 + (i - 1) * columnW
        local titleStr = titleTb[i]
        G_addWrapLb(tvTitleBg, ccp(lbX, titleLbY), titleStr, G_getLS(18,14), columnW - 5, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=titleColor})
    end

    local tvSize=CCSizeMake(tvBg:getContentSize().width,tvTitleBg:getPositionY()-tvTitleBg:getContentSize().height-5)
    local cellW,cellH=tvSize.width,45

    local function tvCallBack(handler,fn,index,cel)
        if fn=="numberOfCellsInTableView" then
            return rowNum
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(cellW,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg3.png",CCRect(14,14,1,1),function()end)
            cellBg:setContentSize(CCSizeMake(cellW,cellH))
            cellBg:setPosition(cellW/2,cellH/2)
            cell:addChild(cellBg)

            if index%2==0 then
                cellBg:setOpacity(255)
            else
                cellBg:setOpacity(0)
            end

            local dataValueTb = valueTb[index + 1]

            -- 每级属性值
            local attributeLbY= G_getH(cellBg)/2
            local attributeLbColor = G_ColorWhite

            local isCurLv = (self.talentLv == (index + 1))

            local lvLb = G_addWrapLb(cellBg, ccp(columnW/2 , attributeLbY), index + 1, G_getLS(18,14), columnW - 5, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=attributeLbColor})
            if isCurLv then
                lvLb:setColor(G_ColorGreenNew)
            end
            for i = 2, columnNum, 1 do
                local lbX = columnW/2 + (i - 1) * columnW
                local attributeStr = dataValueTb[i-1]
                if attributeStr ~= nil then
                    local attLb = G_addWrapLb(cellBg, ccp(lbX, attributeLbY), attributeStr, G_getLS(18,14), columnW - 5, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=attributeLbColor})
                    if isCurLv then
                        attLb:setColor(G_ColorGreenNew)
                    end
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded" then
        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setMaxDisToBottomOrTop(100)
    tv:setPosition(0,3)
    tvBg:addChild(tv)
end

function warAirShipTalentLvInfoSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end