-- 超级装备初始面板
superEquipDialog=commonDialog:new()

function superEquipDialog:new(operatType,callBack,bType,masterId)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

  self.allItemTabs = nil--全部的
  self.tabItemColor12 = nil--白装+绿装
  self.tabItemColor3 = nil--蓝装
  self.tabItemColor4 = nil--紫装
  self.tabItemColor5 = nil--橙装
  self.tabItemColor6 = nil--红装

  self.operatType = operatType --操作类型 1图鉴中显示 2装备基础操作  3装备上阵 4邮件中查看 5装配大师装配 
  self.operatCallBack = callBack -- 装备上阵的回调方法，用于刷新装备了的超级装备
  self.bType = bType--装备上阵所用
  self.masterId = masterId--往大师身上装配所用
  self.btnColorTb = {G_attributeColor,G_PropertyColor18,G_PropertyColor19,G_PropertyColor20,G_PropertyColor21,G_PropertyColor22}
  self.freeGetFlagIcon = nil--免费获取提示图标


  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/superEquip/superEquip_image_1.plist")
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/superEquip/superEquip_image_2.plist")
  return nc
end

function superEquipDialog:resetTab()
    local index = 0
    local tabBtnItem
    local posY = self.bgSize.height-115
    local startX = 20
    local oneWidth = (self.bgLayer:getContentSize().width - startX * 2)/SizeOfTable(self.allTabs)
    for k,v in pairs(self.allTabs) do
        tabBtnItem=v
        tabBtnItem:setPosition(startX + oneWidth/2 + (k - 1) * oneWidth,posY)

        local yscale = 60/tabBtnItem:getContentSize().height
        local xscale = redEquipVoApi:isOpen()==true and 0.72 or 0.85
        local lbScale = 0.8--文字缩放大小
        tabBtnItem:setScaleY(yscale)
        tabBtnItem:setScaleX(xscale)
        local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
        -- tabBtnLabel:setScaleY(xscale * lbScale)
        -- tabBtnLabel:setScaleX(yscale * lbScale)
        tabBtnLabel:setScaleY(xscale)
        tabBtnLabel:setScaleX(yscale)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
            tabBtnLabel:setColor(G_ColorWhite)
        else
            tabBtnLabel:setColor(self.btnColorTb[index + 1])
        end
        index=index+1
    end
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.panelLineBg:getContentSize().height-55))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,posY-23))

    -- 上部遮挡
    self.topforbidSp:setAnchorPoint(ccp(0,1))
    self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,80))
    self.topforbidSp:setPosition(ccp(0,G_VisibleSizeHeight))
end

function superEquipDialog:initTableView()
    local function sortFuncNoColor(a,b)
      local aCfg = superEquipVoApi:getEquipCfgById(a.id)
      local bCfg = superEquipVoApi:getEquipCfgById(b.id)
      if aCfg.lv ~= bCfg.lv then
          return aCfg.lv > bCfg.lv
      elseif aCfg.qiangdu ~= bCfg.qiangdu then
          return aCfg.qiangdu > bCfg.qiangdu
      end
      return a.num > b.num
    end

    local function sortFuncWithColor(a,b)
        local aCfg = superEquipVoApi:getEquipCfgById(a.id)
        local bCfg = superEquipVoApi:getEquipCfgById(b.id)
        if aCfg.color ~= bCfg.color then
           return aCfg.color > bCfg.color
        elseif aCfg.lv ~= bCfg.lv then
          return aCfg.lv > bCfg.lv
        elseif aCfg.qiangdu ~= bCfg.qiangdu then
            return aCfg.qiangdu > bCfg.qiangdu
        end
        return a.num > b.num
    end
    if self.operatType == 5 and self.masterId then
      self.tabItemColor12=superEquipVoApi:getEquipListWhiteAndGreenColor(self.bType,self.masterId)
      self.tabItemColor3=superEquipVoApi:getEquipListByColor(3,self.bType,self.masterId) 
      self.tabItemColor4=superEquipVoApi:getEquipListByColor(4,self.bType,self.masterId)
      self.tabItemColor5=superEquipVoApi:getEquipListByColor(5,self.bType,self.masterId)
      if redEquipVoApi:isOpen()==true then
          self.tabItemColor6=superEquipVoApi:getEquipListByColor(6,self.bType,self.masterId)
      end
    else
      self.tabItemColor12=superEquipVoApi:getEquipListWhiteAndGreenColor(self.bType)
      self.tabItemColor3=superEquipVoApi:getEquipListByColor(3,self.bType) 
      self.tabItemColor4=superEquipVoApi:getEquipListByColor(4,self.bType)
      self.tabItemColor5=superEquipVoApi:getEquipListByColor(5,self.bType)
      if redEquipVoApi:isOpen()==true then
          self.tabItemColor6=superEquipVoApi:getEquipListByColor(6,self.bType)
      end
    end
    table.sort(self.tabItemColor12,sortFuncWithColor)
    table.sort(self.tabItemColor3,sortFuncNoColor)
    table.sort(self.tabItemColor4,sortFuncNoColor)
    table.sort(self.tabItemColor5,sortFuncNoColor)
    if redEquipVoApi:isOpen()==true then
        table.sort(self.tabItemColor6,sortFuncNoColor)
    end
    self.allItemTabs = {}
    if redEquipVoApi:isOpen()==true then
        for k,v in pairs(self.tabItemColor6) do
            table.insert(self.allItemTabs,v)
        end
    end
    for k,v in pairs(self.tabItemColor5) do
      table.insert(self.allItemTabs,v)
    end
    for k,v in pairs(self.tabItemColor4) do
      table.insert(self.allItemTabs,v)
    end
    for k,v in pairs(self.tabItemColor3) do
      table.insert(self.allItemTabs,v)
    end
    for k,v in pairs(self.tabItemColor12) do
      table.insert(self.allItemTabs,v)
    end
    local function callBack(...)
       return self:eventHandler(...)
    end
    

    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-40,self.bgLayer:getContentSize().height-257),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,118))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
    local function onRefresh(event,data)
        if data then
            if self.operatType == 5 and self.masterId then
              if data[1] == 1 or data[2] == 1 then--白或绿变化
                self.tabItemColor12=superEquipVoApi:getEquipListWhiteAndGreenColor(self.bType,self.masterId)
              end
              if data[3] then
                self.tabItemColor3=superEquipVoApi:getEquipListByColor(3,self.bType,self.masterId) 
              end
              if data[4] then
                self.tabItemColor4=superEquipVoApi:getEquipListByColor(4,self.bType,self.masterId)
              end
              if data[5] then
                self.tabItemColor5=superEquipVoApi:getEquipListByColor(5,self.bType,self.masterId)
              end
              if redEquipVoApi:isOpen()==true then
                  if data[6] then
                      self.tabItemColor6=superEquipVoApi:getEquipListByColor(6,self.bType,self.masterId)
                  end
              end
            else
              if data[1] == 1 or data[2] == 1 then--白或绿变化
                self.tabItemColor12=superEquipVoApi:getEquipListWhiteAndGreenColor(self.bType)
              end
              if data[3] then
                self.tabItemColor3=superEquipVoApi:getEquipListByColor(3,self.bType) 
              end
              if data[4] then
                self.tabItemColor4=superEquipVoApi:getEquipListByColor(4,self.bType)
              end
              if data[5] then
                self.tabItemColor5=superEquipVoApi:getEquipListByColor(5,self.bType)
              end
              if redEquipVoApi:isOpen()==true then
                  if data[6] then
                      self.tabItemColor6=superEquipVoApi:getEquipListByColor(6,self.bType)
                  end
              end
            end
            table.sort(self.tabItemColor12,sortFuncWithColor)
            table.sort(self.tabItemColor3,sortFuncNoColor)
            table.sort(self.tabItemColor4,sortFuncNoColor)
            table.sort(self.tabItemColor5,sortFuncNoColor)
            if redEquipVoApi:isOpen()==true then
                table.sort(self.tabItemColor6,sortFuncNoColor)
            end
            self.allItemTabs = {}
            if redEquipVoApi:isOpen()==true then
                for k6,v6 in pairs(self.tabItemColor6) do
                    table.insert(self.allItemTabs,v6)
                end
            end
            for k5,v5 in pairs(self.tabItemColor5) do
                table.insert(self.allItemTabs,v5)
            end
            for k4,v4 in pairs(self.tabItemColor4) do
                table.insert(self.allItemTabs,v4)
            end
            for k3,v3 in pairs(self.tabItemColor3) do
                table.insert(self.allItemTabs,v3)
            end
            for k1,v1 in pairs(self.tabItemColor12) do
                table.insert(self.allItemTabs,v1)
            end
            if self.tv then
                -- local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                -- self.tv:recoverToRecordPoint(recordPoint)
            end
            
            if self.freeGetFlagIcon then
              if superEquipVoApi:checkIfHadFreeCost() == true then
                  self.freeGetFlagIcon:setVisible(true)
              else
                  self.freeGetFlagIcon:setVisible(false)
              end
            end
        end
    end
    self.refreshListener = onRefresh
    eventDispatcher:addEventListener("superEquip.data.refresh",self.refreshListener) 
    
    local topY=118+self.bgLayer:getContentSize().height-257
    local topHeight=self.bgLayer:getContentSize().height-topY
    self.topforbidSp:setContentSize(CCSize(self.bgLayer:getContentSize().width,topHeight))
    self.topforbidSp:setAnchorPoint(ccp(0,0))
    self.topforbidSp:setPosition(0,topY)   
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function superEquipDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
      local num
      if self.selectedTabIndex==0 then
          num = SizeOfTable(self.allItemTabs)
      elseif self.selectedTabIndex==1 then
          num = SizeOfTable(self.tabItemColor12)
      elseif self.selectedTabIndex==2 then
          num = SizeOfTable(self.tabItemColor3)
      elseif self.selectedTabIndex==3 then
          num = SizeOfTable(self.tabItemColor4)
      elseif self.selectedTabIndex==4 then
          num = SizeOfTable(self.tabItemColor5)
      elseif self.selectedTabIndex==5 then
          num = SizeOfTable(self.tabItemColor6)
      end
      --print("num: ", self.selectedTabIndex, num)
      if num > 0 then
        if num % 3 == 0 then
          return num/3
        else
          return num/3 + 1
        end
      else
        return 1
      end
   elseif fn=="tableCellSizeForIndex" then
       return  CCSizeMake(self.bgLayer:getContentSize().width-40,250)
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local showIndexStart = idx * 3

        local tabItem
        if self.selectedTabIndex==0 then
            tabItem = self.allItemTabs
        elseif self.selectedTabIndex==1 then
            tabItem = self.tabItemColor12
        elseif self.selectedTabIndex==2 then
            tabItem = self.tabItemColor3
        elseif self.selectedTabIndex==3 then
            tabItem = self.tabItemColor4
        elseif self.selectedTabIndex==4 then
            tabItem = self.tabItemColor5
        elseif self.selectedTabIndex==5 then
            tabItem = self.tabItemColor6
        end
        if tabItem and SizeOfTable(tabItem) > 0 then
          local function showItemInfo(tag)
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    local showInfoItem = tabItem[tag]
                    require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
                    local smallDialog=superEquipInfoDialog:new()
                    local operatType = self.operatType==nil and 2 or self.operatType
                    smallDialog:init(self.layerNum+1,showInfoItem.id,operatType,self.operatCallBack,self,showInfoItem)
                end
          end
          local function delayshow()
            if self and self.bgLayer then
              local showItem
              local showItemCfg
              local showIndex
              local bgWidth = (self.bgLayer:getContentSize().width-40)/3--（总显示宽度 - 左右两边预留的宽度）/显示总个数=每个框占的宽度
              local bgStartX
              for i=1,3 do --1行显示3个
                showIndex = showIndexStart + i
                if showIndex > SizeOfTable(tabItem) then
                    do return end
                end
                showItem = tabItem[showIndex]
                showItemCfg = superEquipVoApi:getEquipCfgById(showItem.id)
                bgStartX = 0 + bgWidth/2 + (i - 1) * bgWidth
                local equipIcon = superEquipVoApi:getEquipIcon(showItem.id,showItemInfo,showIndex,showItem.num,showItemCfg.qiangdu,nil,nil,self.operatType,redEquipVoApi:getEquipDataById(showItem.id),true,true)
                equipIcon:setTouchPriority(((-(self.layerNum-1)*20-2)))
                equipIcon:setAnchorPoint(ccp(0.5,0))
                equipIcon:setPosition(ccp(bgStartX,0))
                cell:addChild(equipIcon)

                if (showItem.num==showItem:getEquipBattleNum() or showItem.num==showItem:getMasterEquipNum()) and self.operatType~=3 and self.operatType~=5 then
                  local battleBg = CCSprite:createWithSpriteFrameName("superEquipLockBg.png")
                  battleBg:setAnchorPoint(ccp(0.5,0.5))
                  battleBg:setPosition(getCenterPoint(equipIcon))
                  equipIcon:addChild(battleBg)

                  local gsize = 28
                  if G_getCurChoseLanguage()=="en" then
                    gsize = 22
                  end
                  local battleStr = ""
                  if showItem.num==showItem:getEquipBattleNum() then
                    battleStr = getlocal("superEquip_battle")
                  else
                    battleStr = getlocal("skill_equiped")
                  end

                  local battleLb = GetTTFLabel(battleStr,G_t4)
                  battleLb:setAnchorPoint(ccp(0.5,0.5))
                  battleLb:setPosition(getCenterPoint(battleBg))
                  battleBg:addChild(battleLb)
                  battleLb:setColor(G_ColorBlue)
                end
              end
            end
          end
          if idx<=4 then
            delayshow()
          else
            local dly=CCDelayTime:create((idx+1)*0.1)
            local callFunc=CCCallFunc:create(delayshow)
            local seq=CCSequence:createWithTwoActions(dly,callFunc)
            cell:runAction(seq)
          end
        else
            local str = getlocal("superEquip_noEquipTip")
            if self.selectedTabIndex==5 then
                str = str.."\n"..getlocal("sequip_redSe_prompt")
            end
            local noTips=GetTTFLabelWrap(str,G_t5,CCSizeMake(self.bgLayer:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            -- noTips:setColor(G_ColorGreen)
            noTips:setPosition(self.bgLayer:getContentSize().width/2,200-(self.bgLayer:getContentSize().height-257)/2)
            noTips:setAnchorPoint(ccp(0.5,0.5))
            cell:addChild(noTips)
        end
        return cell
    elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
        self.isMoved=true
        G_removeFlicker(self.bgLayer)
   elseif fn=="ccTouchEnded"  then
       
   end
end

function superEquipDialog:tabClickColor(idx)
    local index=0
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            -- local tabBtnItem = v
            -- local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            -- tabBtnLabel:setColor(G_ColorWhite)

         else
            v:setEnabled(true)
            -- local tabBtnItem = v
            -- local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            -- tabBtnLabel:setColor(self.btnColorTb[index + 1])

         end
         index=index+1
    end
end

--点击tab页签 idx:索引
function superEquipDialog:tabClick(idx)
    self:tabClickColor(idx)
    self.tv:reloadData()
    -- if self.selectedTabIndex==5 and self.tabItemColor6 and SizeOfTable(self.tabItemColor6)<=0 then
    --     if self.noRedEquipLb==nil then
    --         self.noRedEquipLb = GetTTFLabelWrap(getlocal("sequip_redSe_prompt"),G_t4,CCSizeMake(self.bgLayer:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --         self.noRedEquipLb:setAnchorPoint(ccp(0.5,0.5))
    --         self.noRedEquipLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+100))
    --         self.bgLayer:addChild(self.noRedEquipLb)
    --     else
    --         self.noRedEquipLb:setVisible(true)
    --     end
    -- else
    --     if self.noRedEquipLb then
    --         self.noRedEquipLb:setVisible(false)
    --     end
    -- end
end

function superEquipDialog:doUserHandler()
    -- 如果选择装备上阵，则不初始化功能按钮
    if self.operatType==3 or self.operatType==5 then
        -- 选择装备上阵的提示
        local prmptLb = GetTTFLabelWrap(getlocal("superEquip_set_troops_prompt"),25,CCSizeMake(self.bgLayer:getContentSize().width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        prmptLb:setAnchorPoint(ccp(0,0.5))
        prmptLb:setPosition(ccp(30,60))
        self.bgLayer:addChild(prmptLb)
        do return end
    end

    local btnLabSize = 25
    if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
      btnLabSize = 20
    end

    local function bookHander()
        require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipBookDialog"
        td=superEquipBookDialog:new()
        local tbArr={getlocal("superEquip_tab_title_0"),getlocal("superEquip_tab_title_2"),getlocal("superEquip_tab_title_3"),getlocal("superEquip_tab_title_4"),getlocal("superEquip_tab_title_5")}
        if redEquipVoApi:isOpen()==true then
            table.insert(tbArr,getlocal("superEquip_tab_title_6"))
        end
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("superEquip_btn_book"),false,self.layerNum + 1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    -- 图鉴
    local itemBook = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",bookHander,1,getlocal("superEquip_btn_book"),btnLabSize)
    itemBook:setPosition(ccp(90,70))
    itemBook:setScale(0.85)

    local function getHandler()
        superEquipVoApi:showGetEquipDialog(self.layerNum+1,self)
        otherGuideMgr:toNextStep() 
    end
    -- 装备获取
    local itemGet = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",getHandler,2,getlocal("superEquip_btn_get"),btnLabSize)
    itemGet:setPosition(ccp(244,70))
    itemGet:setScale(0.85)
    local capInSet1 = CCRect(17, 17, 1, 1)
    local function touchClick()
    end
    self.freeGetFlagIcon=LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet1,touchClick)
    self.freeGetFlagIcon:setPosition(ccp(140,55))
    itemGet:addChild(self.freeGetFlagIcon)
    if superEquipVoApi:checkIfHadFreeCost() == true then
        self.freeGetFlagIcon:setVisible(true)
    else
        self.freeGetFlagIcon:setVisible(false)
    end

    local function bulkSaleHandler()
        superEquipVoApi:showBulkSaleDialog(self.layerNum+1)
    end

    -- 批量分解
    local itemDecompose = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",bulkSaleHandler,3,getlocal("superEquip_btn_decompose"),btnLabSize)
    itemDecompose:setPosition(ccp(398,70))
    itemDecompose:setScale(0.85)

    local function advanceHandler()
        require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipAdvanceDialog"
        local td = superEquipAdvanceDialog:new(self.selectedTabIndex)
        local tbArr={getlocal("superEquip_tab_title_1"),getlocal("superEquip_tab_title_2"),getlocal("superEquip_tab_title_3"),getlocal("superEquip_tab_title_4")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("superEquip_btn_advance"),false,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    -- 装备进阶
    local itemAdvance = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",advanceHandler,4,getlocal("superEquip_btn_advance"),btnLabSize)
    itemAdvance:setPosition(ccp(550,70))
    itemAdvance:setScale(0.85)

    local menu = CCMenu:create()
    menu:addChild(itemBook)
    menu:addChild(itemGet)
    menu:addChild(itemDecompose)
    menu:addChild(itemAdvance)
    menu:setPosition(ccp(0,0))
    menu:setTouchPriority((-(self.layerNum-1)*20-4))
    self.bgLayer:addChild(menu)
end

function superEquipDialog:tick()
	
end

function superEquipDialog:showCompleted()
    if self.operatType==3 or self.operatType==5 then
        G_hideAllCommonDialog(self)
    end
end

function superEquipDialog:dispose()
    eventDispatcher:removeEventListener("superEquip.data.refresh",self.refreshListener)

    if self.operatType==3 or self.operatType==5 then
        G_displayAllCommonDialog()
    end

    self.refreshListener = nil
    self.allItemTabs = nil--全部的
    self.tabItemColor12 = nil--白装+绿装
    self.tabItemColor3 = nil--蓝装
    self.tabItemColor4 = nil--紫装
    self.tabItemColor5 = nil--橙装
    self.tabItemColor6 = nil--红装

    self.operatType = nil--操作类型
    self.btnColorTb = nil
    self.freeGetFlagIcon = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/superEquip/superEquip_image_1.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquip_image_1.pvr.ccz")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/superEquip/superEquip_image_2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquip_image_2.pvr.ccz")
end
