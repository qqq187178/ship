--指挥官勋章按位置展示面板
medalPosDialog=commonDialog:new()

function medalPosDialog:new(posIndex)
    local nc={
    	posIndex=posIndex,--勋章位置
        medalTbInPos = nil,--可装配到当前位置上的勋章集合(不包含已装配上的)
        cellWidth = nil,
        cellHeight = nil,
	}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/nbSkill.plist")
    spriteController:addTexture("public/nbSkill.pvr.ccz")
    return nc
end

--设置对话框里的tableView
function medalPosDialog:initTableView()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight-105))
    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,20)) 

    self.medalTbInPos = medalVoApi:getMedalsByPos(self.posIndex,false)
    local tvHeight = G_VisibleSizeHeight-110
    self.cellWidth = G_VisibleSizeWidth - 40
    self.cellHeight = 160
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,tvHeight),nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum-1)*20-3))
    self.tv:setPosition(ccp(20,20))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
    self.noLabel = GetTTFLabelWrap(getlocal("medal_pos_noTip"),G_getLS(G_t5,16),CCSizeMake(G_VisibleSizeWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noLabel:setAnchorPoint(ccp(0.5,0.5))
    self.noLabel:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 200))
    self.bgLayer:addChild(self.noLabel)
    if self.medalTbInPos and SizeOfTable(self.medalTbInPos) > 0 then
        self.noLabel:setVisible(false)
    end
    local function refreshListener(event,data)
        self:update()
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("medal.data.refresh",refreshListener)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function medalPosDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.medalTbInPos and SizeOfTable(self.medalTbInPos) > 0 then
            return SizeOfTable(self.medalTbInPos)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.cellWidth,self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick(hd,fn,idx)
        end
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("nbSkillBorder1.png",CCRect(79, 43, 1, 1),cellClick)
        backSprie:setContentSize(CCSizeMake(self.cellWidth, self.cellHeight-4))
        backSprie:setAnchorPoint(ccp(0,0))
        backSprie:setPosition(ccp(0,2))
        cell:addChild(backSprie)
        
        local medalId = self.medalTbInPos[idx+1]
        local function showInfoHandler(tag)
            if self.tv and self.tv:getIsScrolled()==true then
                do return end
            end
            medalVoApi:showMedalInfoDialog(medalId,self.layerNum+1)
        end
        local medalIcon = medalVoApi:getMedalIcon(medalId,showInfoHandler,nil,true)
        medalIcon:setTouchPriority(-(self.layerNum-1)*20-2)
        medalIcon:setAnchorPoint(ccp(0.5,0.5))
        medalIcon:setPosition(60,self.cellHeight/2)
        cell:addChild(medalIcon)

        local nameStr = medalVoApi:getMedalName(medalId)
        if nameStr then
            local medalLbName = GetTTFLabelWrap(nameStr,G_getLS(G_t5,16),CCSizeMake(self.cellWidth - 330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            medalLbName:setAnchorPoint(ccp(0,0.5))
            medalLbName:setPosition(ccp(130,self.cellHeight - 50))
            cell:addChild(medalLbName)
        end

        local medalVo = medalVoApi:getMedalVoById(medalId)
        if medalVo then
            local attTb = medalVo:getAtt()
            local attX,attY = 130,50
            local attTypeTb = medalVo:getAttType()
            for i=1,SizeOfTable(attTypeTb) do
                local attType = attTypeTb[i]
                local value = 0
                if attTb and attTb[attType] then
                    value=attTb[attType] * 100
                end
                if value > 0 then
                    local attrStr,pic = medalVoApi:getAttrByType(attType)
                    attrStr = attrStr..":+"..string.format("%.2f",value).."%"

                    local medalLbDes = GetTTFLabelWrap(attrStr,G_t13,CCSizeMake(self.cellWidth - 330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    medalLbDes:setAnchorPoint(ccp(0,0.5))
                    medalLbDes:setPosition(ccp(attX,attY))
                    cell:addChild(medalLbDes)
                    attY = attY - medalLbDes:getContentSize().height - 5
                end
            end

            local suitType = medalVo:getCfgSuitType()
            if suitType then
                local hadNum = medalVoApi:getMedalPosedNumBySuitType(suitType)
                if hadNum > 0 then
                    local suitNameLb = GetTTFLabelWrap(getlocal("medal_suit_had",{hadNum}),G_getLS(G_t15,16),CCSizeMake(self.cellWidth - 330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    suitNameLb:setAnchorPoint(ccp(0,0.5))
                    suitNameLb:setPosition(ccp(130,80))
                    cell:addChild(suitNameLb)
                end
            end
        end

        local function callBack( ... )
            self:close()
        end

        local function doHandler()
          if self.tv and self.tv:getIsScrolled()==true then
            do return end
          end
          PlayEffect(audioCfg.mouseClick) 
          medalVoApi:wearMedal(medalId,callBack)
        end
        local doItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",doHandler,idx+1,getlocal("alienWeapon_wear"),G_t8)
        doItem:setAnchorPoint(ccp(0.5,0.5))
        local doBtn=CCMenu:createWithItem(doItem)
        doBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        doBtn:setPosition(ccp(self.cellWidth - doItem:getContentSize().width/2 - 20,self.cellHeight/2))
        cell:addChild(doBtn)
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function medalPosDialog:update()
    self.medalTbInPos = medalVoApi:getMedalsByPos(self.posIndex,false)
    if self.medalTbInPos and SizeOfTable(self.medalTbInPos) > 0 then
        self.noLabel:setVisible(false)
    else
        self.noLabel:setVisible(true)
    end

    if self.tv then
        self.tv:reloadData()
    end
end

function medalPosDialog:tick()
    
end

function medalPosDialog:dispose()
    eventDispatcher:removeEventListener("medal.data.refresh",self.refreshListener)
    self.refreshListener = nil
    self.posIndex = nil
    self.medalTbInPos = nil
	self.cellWidth=nil
    self.cellHeight=nil   
    self.noLabel = nil 
    spriteController:removePlist("public/nbSkill.plist")
    spriteController:removeTexture("public/nbSkill.pvr.ccz")
end




