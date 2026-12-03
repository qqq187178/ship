playerPhotoDialog=commonDialog:new()

function playerPhotoDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.tv = nil -- 页面上下的滚动区域

	self.tvLevel=nil -- 等级头像
	self.tvVip=nil  -- vip头像
  self.tvProp = nil
  self.tvOld = nil
  
  self.levelTable=nil -- 等级头像
  self.vipTable=nil  -- vip头像
  self.propTable = nil
  self.oldTable = nil


  self.select = nil -- 选中的头像
  self.selectBox = nil -- 选中框
    if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/hero_icon_ar.plist")
    end

	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhotoChange.plist")

	return nc
end

function playerPhotoDialog:initTableView()
  	self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  	self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, G_VisibleSizeHeight-115))
  	self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 20))
    
    self.levelTable=playerVoApi:getPhotoCfgByType("level") -- 等级头像
    self.vipTable=playerVoApi:getPhotoCfgByType("vip")  -- vip头像
    self.propTable = playerVoApi:getPhotoCfgByType("prop")
    self.oldTable = playerVoApi:getPhotoCfgByType("old")

    local function callBack(...)
		return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
	  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(1700,G_VisibleSize.height-232),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-10)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,128))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)


    local function use()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        PlayEffect(audioCfg.mouseClick)
        base:setWait()
        -- base:setNetWait()
        local function afterUsedCall(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.userinfo then
                    base:cancleWait()
                    -- base:cancleNetWait()
                    self:close()
                end
            end
        end
        socketHelper:changePlayerPhoto(self.select.id,afterUsedCall)
     end
     
     local btnSize=25
    if G_getCurChoseLanguage()=="ru" then
        btnSize=22
    end
    self.menuItemUse = GetButtonItem("newUI_btn.png","newUI_btn_down.png","newUI_btn_down.png",use,nil,getlocal("use"),btnSize);

    local useBtn = CCMenu:createWithItem(self.menuItemUse)
    useBtn:setTouchPriority(-(self.layerNum-1)*20-10)
    useBtn:setPosition(ccp(self.bgLayer:getContentSize().width/2,75))
    self.bgLayer:addChild(useBtn,2)
    self.menuItemUse:setEnabled(false)
end

function playerPhotoDialog:updateAfterLeverUp()
  if self.tvLevel ~= nil then
    self.tvLevel:reload()
  end
  self:updateBtn()
end

function playerPhotoDialog:updateBtn()
  if self.select ~= nil and tonumber(playerVoApi:getPic()) ~= tonumber(RemoveFirstChar(self.select.id)) then
     self.menuItemUse:setEnabled(true)
  else
     self.menuItemUse:setEnabled(false)
  end
end

function playerPhotoDialog:resetSelectedBox(cell)
  if self.selectBox ~= nil then
    self.selectBox:stopAllActions()
    self.selectBox:removeFromParentAndCleanup(true)
    self.selectBox = nil
  end

  if self.select ~= nil then
    self.selectBox =CCSprite:createWithSpriteFrameName("changePicSelect.png")
    self.selectBox:setPosition(ccp(79,87))
    cell:addChild(self.selectBox,100)
    
    local scaleTo1=CCScaleTo:create(1.2,1.05,1.05)

    local scaleTo2=CCScaleTo:create(1.2,1.0,1.0)

    local seq=CCSequence:createWithTwoActions(scaleTo1,scaleTo2)
    self.selectBox:runAction(CCRepeatForever:create(seq))
  end

end

function playerPhotoDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 4
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(1700,246)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local function cellClick( ... )
      -- body
    end

    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("changePicMask.png",CCRect(70, 70, 10, 10),cellClick)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, 226))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setIsSallow(false)
    backSprie:setPosition(ccp(0,0))
    cell:addChild(backSprie)


    local backSprie1=CCSprite:createWithSpriteFrameName("changePicTitle.png")
    backSprie1:setAnchorPoint(ccp(0,1))
  	backSprie1:setPosition(ccp(0,238))
  	cell:addChild(backSprie1)

    local typeStr
    if idx == 0 then
        typeStr = getlocal("player_photo_titleByOld")
        local function callBackOld(...)
           return self:eventOldHandler(...)
        end
        -- 主界面下方 功能按钮 的tableView
        local hd= LuaEventHandler:createHandler(callBackOld)
        self.tvOld=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 80,170),nil)
        self.tvOld:setAnchorPoint(ccp(0,0))
        self.tvOld:setPosition(ccp(10,12))
        self.tvOld:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
        cell:addChild(self.tvOld)
        self.tvOld:setMaxDisToBottomOrTop(100)
    elseif idx == 1 then
        typeStr = getlocal("player_photo_titleByLevel")
        local function callBackLevel(...)
           return self:eventLevelHandler(...)
        end
        -- 主界面下方 功能按钮 的tableView
        local hd= LuaEventHandler:createHandler(callBackLevel)
        self.tvLevel=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 80,170),nil)
        self.tvLevel:setAnchorPoint(ccp(0,0))
        self.tvLevel:setPosition(ccp(10,12))
        self.tvLevel:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
        cell:addChild(self.tvLevel)
        self.tvLevel:setMaxDisToBottomOrTop(100)
    elseif idx == 2 then
        typeStr = getlocal("player_photo_titleByVip")
        local function callBackVip(...)
           return self:eventVipHandler(...)
        end
        -- 主界面下方 功能按钮 的tableView
        local hd= LuaEventHandler:createHandler(callBackVip)
        self.tvVip=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 80,170),nil)
        self.tvVip:setAnchorPoint(ccp(0,0))
        self.tvVip:setPosition(ccp(10,12))
        self.tvVip:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
        cell:addChild(self.tvVip)
        self.tvVip:setMaxDisToBottomOrTop(100)
    elseif idx == 3 then
        typeStr = getlocal("player_photo_titleByProp")
        local function callBackProp(...)
           return self:eventPropHandler(...)
        end
        -- 主界面下方 功能按钮 的tableView
        local hd= LuaEventHandler:createHandler(callBackProp)
        self.tvProp=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 80,170),nil)
        self.tvProp:setAnchorPoint(ccp(0,0))
        self.tvProp:setPosition(ccp(10,12))
        self.tvProp:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
        cell:addChild(self.tvProp)
        self.tvProp:setMaxDisToBottomOrTop(100)
    end
    
    local textSize=30
    if G_getCurChoseLanguage()=="ru" then
        textSize=20
    end
  	local typeLabel=GetTTFLabel(typeStr,textSize)
  	typeLabel:setAnchorPoint(ccp(0,0.5))
  	typeLabel:setPosition(35,backSprie1:getContentSize().height/2)
    backSprie1:addChild(typeLabel)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end


--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function playerPhotoDialog:eventLevelHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        local cNum=SizeOfTable(self.levelTable)
        return cNum
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize = CCSizeMake(154,170)
              return  tmpSize
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()
       local function touch1(object,fn,tag)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false and self.tvLevel:getScrollEnable()==true and self.tvLevel:getIsScrolled()==false then
                PlayEffect(audioCfg.mouseClick)
                local cfg = self.levelTable[tag]
                if playerVoApi:getPlayerLevel() < tonumber(cfg.level) then
                    local td=smallDialog:new()
                    local tabStr={getlocal("player_photo_schedule",{playerVoApi:getPlayerLevel(),cfg.level}),"\n",getlocal("player_photo_unlockByLevel",{cfg.level})}
                    local dialog=td:initPlayerPhotoDetail(self.layerNum+1,tabStr,25,nil,cfg.icon)
                    sceneGame:addChild(dialog,self.layerNum+1)
                else
                  --已激活的添加选中状态
                  self.select = cfg
                  self:updateBtn()
                  self:resetSelectedBox(cell)
                end
            end

        end

        local cfg = self.levelTable[idx+1]

        local iconSp=CCSprite:createWithSpriteFrameName(cfg.icon)
        iconSp:setScale(146/iconSp:getContentSize().width)
        iconSp:setAnchorPoint(ccp(0,0))
        iconSp:setPosition(ccp(2,8))
        cell:addChild(iconSp)

        local icon=LuaCCSprite:createWithSpriteFrameName("changePicBox.png",touch1)

        -- local icon = GetBgIcon(cfg.icon,touch1,"changePicBox.png",148,nil);
        icon:setTouchPriority(-(self.layerNum-1)*20-6)
        icon:setAnchorPoint(ccp(0,0))
        icon:setPosition(ccp(2,8))
        icon:setTag(idx+1)

        local function tmpFunc()
      
  	    end
  	    local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
  	    maskSp:setOpacity(180)
  	    maskSp:setContentSize(icon:getContentSize())
  	    maskSp:setPosition(getCenterPoint(icon))
  	    icon:addChild(maskSp)
  	    maskSp:setVisible(false)

        if playerVoApi:getPlayerLevel() < tonumber(cfg.level) then
  	        maskSp:setVisible(true)
  	    end
        
        cell:addChild(icon)
        
        if self.select == nil and self.selectBox == nil and playerVoApi:getPic() ~= nil and tonumber(RemoveFirstChar(cfg.id)) == tonumber(playerVoApi:getPic()) then
            self.select = cfg
            self:resetSelectedBox(cell)
        end
        
       return cell
   elseif fn=="ccTouchBegan" then
        self.isMoved=false
   elseif fn=="ccTouchMoved" then
        self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
            return 0
        elseif littleHelperGuide and littleHelperGuide:isNewGuiding()==true then
          return 0
        else
            return 1
        end
   end
end


function playerPhotoDialog:eventVipHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        local cNum=SizeOfTable(self.vipTable)
        return cNum
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize = CCSizeMake(154,170)--90改为100 dandan_update
              return  tmpSize
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function touch1(object,fn,tag)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false and  self.tvVip:getScrollEnable()==true and self.tvVip:getIsScrolled()==false then
                PlayEffect(audioCfg.mouseClick)
                local cfg = self.vipTable[tag]
                local isNew = playerVoApi:checkIfIsNewByID(cfg.id)
                local vip = playerVoApi:getVipLevel()
                if vip  < tonumber(cfg.vip) then
                    local td=smallDialog:new()
                    local tabStr={getlocal("player_photo_schedule",{vip,cfg.vip}),"\n",getlocal("player_photo_unlockByVip",{cfg.vip})}
                    local dialog=td:initPlayerPhotoDetail(self.layerNum+1,tabStr,25,nil,cfg.icon,isNew)
                    sceneGame:addChild(dialog,self.layerNum+1)
                else
                  --已激活的添加选中状态
                  self.select = cfg
                  self:updateBtn()
                  self:resetSelectedBox(cell)
                end
            end

        end

        local cfg = self.vipTable[idx+1]
        local iconSp=CCSprite:createWithSpriteFrameName(cfg.icon)
        iconSp:setScale(146/iconSp:getContentSize().width)
        iconSp:setAnchorPoint(ccp(0,0))
        iconSp:setPosition(ccp(2,8))
        cell:addChild(iconSp)

        local icon=LuaCCSprite:createWithSpriteFrameName("changePicBox.png",touch1)
        -- local icon = GetBgIcon(cfg.icon,touch1,"changePicBox.png",150,nil);
        icon:setTouchPriority(-(self.layerNum-1)*20-6)
        icon:setAnchorPoint(ccp(0,0))
        icon:setPosition(ccp(2,8))
        icon:setTag(idx+1)

        local isNew = playerVoApi:checkIfIsNewByID(cfg.id)
        if isNew then
            local newIcon=CCSprite:createWithSpriteFrameName("changePic_new.png")
            newIcon:setAnchorPoint(ccp(0.5,0.5))
            newIcon:setScale(0.5)
            newIcon:setRotation(20)
            newIcon:setPosition(ccp(icon:getContentSize().width-35,icon:getContentSize().height-20))
            icon:addChild(newIcon,2)
        end

        local function tmpFunc()
      
        end
        local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
        maskSp:setOpacity(180)
        maskSp:setContentSize(icon:getContentSize())
        maskSp:setPosition(getCenterPoint(icon))
        icon:addChild(maskSp,1)
        maskSp:setVisible(false)

        if playerVoApi:getVipLevel() < tonumber(cfg.vip) then
            maskSp:setVisible(true)
        end

        cell:addChild(icon)

        if self.select == nil and self.selectBox == nil and playerVoApi:getPic() ~= nil and tonumber(RemoveFirstChar(cfg.id)) == tonumber(playerVoApi:getPic()) then
            self.select = cfg
            self:resetSelectedBox(cell)
        end
        return cell
   elseif fn=="ccTouchBegan" then
        self.isMoved=false
   elseif fn=="ccTouchMoved" then
        self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
            return 0
        elseif littleHelperGuide and littleHelperGuide:isNewGuiding()==true then
          return 0
        else
            return 1
        end
   end
end


function playerPhotoDialog:eventPropHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        local cNum=SizeOfTable(self.propTable)
        return cNum
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize = CCSizeMake(154,170)
              return  tmpSize
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()

       local function touch1(object,fn,tag)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false and self.tvProp:getScrollEnable()==true and self.tvProp:getIsScrolled()==false then
                PlayEffect(audioCfg.mouseClick)
                local cfg = self.propTable[tag]
                local item = propCfg[cfg.prop]
                if playerVoApi:checkIfActiveById(cfg.id) == false then -- 没有激活
                    local itemName = ""
                    if item ~= nil and item.name ~= nil then
                        itemName = getlocal(item.name)
                    end
                    local td=smallDialog:new()
                    local tabStr={getlocal("player_photo_unlockByProp",{itemName})}

                    local dialog=td:initPlayerPhotoDetail(self.layerNum+1,tabStr,25,nil,cfg.icon)--
                    sceneGame:addChild(dialog,self.layerNum+1)
                else
                    self.select = cfg
                    self:updateBtn()
                    self:resetSelectedBox(cell)
                end
            end

        end


        local cfg = self.propTable[idx+1]
        local iconSp=CCSprite:createWithSpriteFrameName(cfg.icon)
        iconSp:setScale(146/iconSp:getContentSize().width)
        iconSp:setAnchorPoint(ccp(0,0))
        iconSp:setPosition(ccp(2,8))
        cell:addChild(iconSp)

        local icon=LuaCCSprite:createWithSpriteFrameName("changePicBox.png",touch1)
        -- local icon = GetBgIcon(cfg.icon,touch1,"changePicBox.png",150,nil);
        icon:setTouchPriority(-(self.layerNum-1)*20-6)
        icon:setAnchorPoint(ccp(0,0))
        icon:setPosition(ccp(2,8))
        icon:setTag(idx+1)

        local isNew = playerVoApi:checkIfIsNewByID(cfg.id)
        if isNew then
            local newIcon=CCSprite:createWithSpriteFrameName("changePic_new.png")
            newIcon:setAnchorPoint(ccp(0.5,0.5))
            newIcon:setScale(0.5)
            newIcon:setRotation(20)
            newIcon:setPosition(ccp(icon:getContentSize().width-35,icon:getContentSize().height-20))
            icon:addChild(newIcon,2)
        end

        local function tmpFunc()
      
      end
      local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
      maskSp:setOpacity(180)
      maskSp:setContentSize(icon:getContentSize())
      maskSp:setPosition(getCenterPoint(icon))
      icon:addChild(maskSp)
      maskSp:setVisible(false)

      if playerVoApi:checkIfActiveById(cfg.id) == false then
          maskSp:setVisible(true)
      end
      
      cell:addChild(icon)

      if self.select == nil and self.selectBox == nil and playerVoApi:getPic() ~= nil and tonumber(RemoveFirstChar(cfg.id)) == tonumber(playerVoApi:getPic()) then
          self.select = cfg
          self:resetSelectedBox(cell)
      end

      return cell
   elseif fn=="ccTouchBegan" then
        self.isMoved=false
   elseif fn=="ccTouchMoved" then
        self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
            return 0
        elseif littleHelperGuide and littleHelperGuide:isNewGuiding()==true then
          return 0
        else
            return 1
        end
   end
end



function playerPhotoDialog:eventOldHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        local cNum=SizeOfTable(self.oldTable)
        return cNum
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize = CCSizeMake(154,170)
              return  tmpSize
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()

       local function touch1(object,fn,tag)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false and  self.tvOld:getScrollEnable()==true and self.tvOld:getIsScrolled()==false then
                PlayEffect(audioCfg.mouseClick)

                local cfg = self.oldTable[tag]
                self.select = cfg
                self:updateBtn()
                self:resetSelectedBox(cell)
            end

        end


        local cfg = self.oldTable[idx+1]
        local iconSp=CCSprite:createWithSpriteFrameName(cfg.icon)
        iconSp:setScale(146/iconSp:getContentSize().width)
        iconSp:setAnchorPoint(ccp(0,0))
        iconSp:setPosition(ccp(2,8))
        cell:addChild(iconSp)

        local icon=LuaCCSprite:createWithSpriteFrameName("changePicBox.png",touch1)
        -- local icon = GetBgIcon(cfg.icon,touch1,"changePicBox.png",150,nil);
        icon:setTouchPriority(-(self.layerNum-1)*20-6)
        icon:setAnchorPoint(ccp(0,0))
        icon:setPosition(ccp(2,8))
        icon:setTag(idx+1)

        cell:addChild(icon)
        local isNew = (cfg.id == "p201" or cfg.id == "p202")
        if isNew then
            local newIcon=CCSprite:createWithSpriteFrameName("changePic_new.png")
            newIcon:setAnchorPoint(ccp(0.5,0.5))
            newIcon:setScale(0.5)
            newIcon:setRotation(20)
            newIcon:setPosition(ccp(icon:getContentSize().width-35,icon:getContentSize().height-20))
            icon:addChild(newIcon,2)
        end

        if self.select == nil and self.selectBox == nil and playerVoApi:getPic() ~= nil and tonumber(RemoveFirstChar(cfg.id)) == tonumber(playerVoApi:getPic()) then
            self.select = cfg
            self:resetSelectedBox(cell)
        end

      return cell
   elseif fn=="ccTouchBegan" then
        self.isMoved=false
   elseif fn=="ccTouchMoved" then
        self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
            return 0
        elseif littleHelperGuide and littleHelperGuide:isNewGuiding()==true then
          return 0
        else
            return 1
        end
   end
end

function playerPhotoDialog:dispose()
  self.tv = nil -- 页面上下的滚动区域

  self.tvLevel=nil -- 等级头像
  self.tvVip=nil  -- vip头像
  self.tvProp = nil
  self.tvOld = nil
  
  self.levelTable=nil -- 等级头像
  self.vipTable=nil  -- vip头像
  self.propTable = nil
  self.oldTable = nil


  self.select = nil -- 选中的头像
  if self and self.selectBox ~= nil then
    self.selectBox:stopAllActions()
  end
  self.selectBox = nil -- 选中框
    if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ar/hero_icon_ar.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("ar/hero_icon_ar.png")
    end

  CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons1.plist")--英雄头像
  CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons2.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/player/playerPhotoChange.plist")
end
