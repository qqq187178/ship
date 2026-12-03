showChatUseRedBagDialog = smallDialog:new()

function showChatUseRedBagDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.heroIconTb = {}
    return nc
end

function showChatUseRedBagDialog:init(layerNum,rdTb,titleStr)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.rdTb=rdTb

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("chat_bkg4.png", CCRect(435, 150, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(500, 450)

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
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(titleStr, 22)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    self.tvH=#self.rdTb*120
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(visibleSizeWidth,self.bgSize.height-50-20),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,10)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv)


    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("chat_btn9.png","chat_btn9.png","chat_btn9.png",closeFun,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1+1)*20-8)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    self.bgLayer:addChild(closeBtn)
end

function showChatUseRedBagDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return #self.rdTb
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.bgSize.width,120)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    G_addScale9Sp(cell, ccp(10,0), "chat_bkg9.png", CCRect(20,20,1,1), CCSizeMake(480,110), {anchorCcp=ccp(0,0)} )

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end

    local rd=FormatItem(self.rdTb[idx+1])[1]
    G_addItem(cell, self.layerNum, ccp(20,10), 80, rd, {anchorCcp=ccp(0,0), touchNum=5, isHideInfoPanelNum=true})
    G_addLb(cell, ccp(110, 82), rd.name, G_getLS(20,16), {anchorCcp=ccp(0,1)})
    G_addLb(cell, ccp(110, 18), "x"..rd.num, G_getLS(20,16), {anchorCcp=ccp(0,0)})
    
    local function useFun()
        if base.redGiftSwitch == 0 then
          require "luascript/script/game/gamemodel/friends/friendMailVoApi"
          friendMailVoApi:showSendRedBagSelectFriendDialog(self.layerNum, rd.id)
        else
          local function sendSuccess()
              if self then
                 self:close()
              end
          end
          bagVoApi:showSelectRedBagDialog(self.layerNum+1,rd.id,sendSuccess)
        end
    end
    G_addBtn(cell, self.layerNum+1, ccp(self.bgSize.width-15, 50), getlocal("use"), "ac_common_btn17.png", "ac_common_btn18.png", useFun, {anchorCcp=ccp(1,0.5), touchNum=5})
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

