superEquipBookDialog=commonDialog:new()

function superEquipBookDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.allBookTabs = nil--全部的
    self.bookTabsColor12 = nil--绿装
    self.bookTabsColor3 = nil--蓝装
    self.bookTabsColor4 = nil--紫装
    self.bookTabsColor5 = nil--橙装
    self.bookTabsColor6 = nil--红装

    self.tvTab = nil
    self.btnColorTb = {G_attributeColor,G_PropertyColor18,G_PropertyColor19,G_PropertyColor20,G_PropertyColor21,G_PropertyColor22}
    return nc
end

--设置或修改每个Tab页签
function superEquipBookDialog:resetTab()
    local index=0
    local startX = 20
    local oneWidth = (self.bgLayer:getContentSize().width - startX * 2)/SizeOfTable(self.allTabs)
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(startX + oneWidth/2 + (k - 1) * oneWidth,self.bgSize.height-tabBtnItem:getContentSize().height/2-90)
        local yscale = 60/tabBtnItem:getContentSize().height
        local xscale = redEquipVoApi:isOpen()==true and 0.72 or 0.85
        local lbScale = 0.8--文字缩放大小
        tabBtnItem:setScaleY(yscale)
        tabBtnItem:setScaleX(xscale)
        local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
        tabBtnLabel:setScaleY(xscale * lbScale)
        tabBtnLabel:setScaleX(yscale * lbScale)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
            tabBtnLabel:setColor(G_ColorWhite)
        else
            tabBtnLabel:setColor(self.btnColorTb[index + 1])
        end
        index=index+1
    end
end
--设置对话框里的tableView
function superEquipBookDialog:initTableView()
    local function sortFuncNoColor(a,b)
      local aCfg = superEquipVoApi:getEquipCfgById(a.id)
      local bCfg = superEquipVoApi:getEquipCfgById(b.id)
      if aCfg.etype ~= bCfg.etype then
           return aCfg.etype < bCfg.etype
      end
      return aCfg.qiangdu > bCfg.qiangdu
    end

    local function sortFuncWithColor(a,b)
        local aCfg = superEquipVoApi:getEquipCfgById(a.id)
        local bCfg = superEquipVoApi:getEquipCfgById(b.id)
        if aCfg.color ~= bCfg.color then
           return aCfg.color > bCfg.color
        elseif aCfg.etype ~= bCfg.etype then
           return aCfg.etype < bCfg.etype
        end
        return aCfg.qiangdu > bCfg.qiangdu
    end
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-55))
    self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40,G_VisibleSize.height-170))
    
    self.bookTabsColor12=superEquipVoApi:getEquipCfgWhiteAndGreenColor()
    self.bookTabsColor3=superEquipVoApi:getEquipCfgByColor(3)
    self.bookTabsColor4=superEquipVoApi:getEquipCfgByColor(4)
    self.bookTabsColor5=superEquipVoApi:getEquipCfgByColor(5)
    if redEquipVoApi:isOpen()==true then
        self.bookTabsColor6=superEquipVoApi:getEquipCfgByColor(6)
    end

    table.sort(self.bookTabsColor12,sortFuncWithColor)
    table.sort(self.bookTabsColor3,sortFuncNoColor)
    table.sort(self.bookTabsColor4,sortFuncNoColor)
    table.sort(self.bookTabsColor5,sortFuncNoColor)
    if redEquipVoApi:isOpen()==true then
        table.sort(self.bookTabsColor6,sortFuncNoColor)
    end

    self.allBookTabs = {}
    if redEquipVoApi:isOpen()==true then
        for k,v in pairs(self.bookTabsColor6) do
            table.insert(self.allBookTabs,v)
        end
    end
    for k,v in pairs(self.bookTabsColor5) do
      table.insert(self.allBookTabs,v)
    end
    for k,v in pairs(self.bookTabsColor4) do
      table.insert(self.allBookTabs,v)
    end
    for k,v in pairs(self.bookTabsColor3) do
      table.insert(self.allBookTabs,v)
    end
    for k,v in pairs(self.bookTabsColor12) do
      table.insert(self.allBookTabs,v)
    end
    
    self.tvTab = {}
    for i=1,6 do
      local function callBack(handler,fn,idx,cel)
        return self:eventHandler(handler,fn,idx,cel,i)
      end
      local hd= LuaEventHandler:createHandler(callBack)
      local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-40,self.bgLayer:getContentSize().height-175),nil)
      self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
      tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
      tv:setMaxDisToBottomOrTop(120) 
      self.bgLayer:addChild(tv)
      self.tvTab[i] = tv
      if i == 1 then
        tv:setPosition(ccp(20,33))
      else
        tv:setPosition(ccp(999333,0))
        tv:setVisible(false)
      end
    end

    local topY=20+self.bgLayer:getContentSize().height-155
    local topHeight=self.bgLayer:getContentSize().height-topY
    self.topforbidSp:setContentSize(CCSize(self.bgLayer:getContentSize().width,topHeight))
    self.topforbidSp:setPosition(0,topY)
      
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function superEquipBookDialog:eventHandler(handler,fn,idx,cel,tabIndex)
   if fn=="numberOfCellsInTableView" then
      local num
      if tabIndex==1 then
          num = SizeOfTable(self.allBookTabs)
      elseif tabIndex==2 then
          num = SizeOfTable(self.bookTabsColor12)
      elseif tabIndex==3 then
          num = SizeOfTable(self.bookTabsColor3)
      elseif tabIndex==4 then
          num = SizeOfTable(self.bookTabsColor4)
      elseif tabIndex==5 then
          num = SizeOfTable(self.bookTabsColor5)
      elseif tabIndex==6 then
          num = SizeOfTable(self.bookTabsColor6)
      end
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
        if tabIndex==1 then
            tabItem = self.allBookTabs
        elseif tabIndex==2 then
            tabItem = self.bookTabsColor12
        elseif tabIndex==3 then
            tabItem = self.bookTabsColor3
        elseif tabIndex==4 then
            tabItem = self.bookTabsColor4
        elseif tabIndex==5 then
            tabItem = self.bookTabsColor5
        elseif tabIndex==6 then
            tabItem = self.bookTabsColor6
        end
        local function showItemInfo(tag)
              if self.tvTab[tabIndex]:getScrollEnable()==true and self.tvTab[tabIndex]:getIsScrolled()==false then
                  if G_checkClickEnable()==false then
                      do
                          return
                      end
                  else
                      base.setWaitTime=G_getCurDeviceMillTime()
                  end
                  local showInfoItem = tabItem[tag]
                  local equipVo = superEquipVoApi:getEquipVoMaxLvByIdAndColor(showInfoItem.id,showInfoItem.color)
                  if equipVo ~= nil then
                    showInfoItem = superEquipVoApi:getEquipCfgById(equipVo.id)
                  end
                  require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
                  local smallDialog=superEquipInfoDialog:new()
                  smallDialog:init(self.layerNum+ 1,showInfoItem.id,1)
              end
        end
        local function delayshow()
          if self and self.bgLayer then
            local showItem
            local showIndex
            local bgWidth = (self.bgLayer:getContentSize().width-40)/3--（总显示宽度 - 左右两边预留的宽度）/显示总个数=每个框占的宽度
            local bgStartX
            for i=1,3 do --1行显示3个
              showIndex = showIndexStart + i
              if showIndex > SizeOfTable(tabItem) then
                  do return end
              end
              showItem = tabItem[showIndex]
              local equipVo = superEquipVoApi:getEquipVoMaxLvByIdAndColor(showItem.id,showItem.color)
              bgStartX = 0 + bgWidth/2 + (i - 1) * bgWidth
              local equipIcon = superEquipVoApi:getEquipIcon(showItem.id,showItemInfo,showIndex,nil,showItem.qiangdu,nil,nil,nil,nil,true,true)
              local icon = tolua.cast(equipIcon:getChildByTag(10901),"CCSprite")
              if icon then
                icon:setPosition(ccp(equipIcon:getContentSize().width/2,equipIcon:getContentSize().height/2+40))
              end
              equipIcon:setTouchPriority(((-(self.layerNum-1)*20-2)))
              equipIcon:setAnchorPoint(ccp(0.5,0))
              equipIcon:setPosition(ccp(bgStartX,10))
              cell:addChild(equipIcon)
              if equipVo == nil then
                local mask = CCSprite:createWithSpriteFrameName("superEquipIconBgMask.png")
                mask:setOpacity(180)
                mask:setAnchorPoint(ccp(0.5,0))
                mask:setPosition(ccp(bgStartX,10))
                cell:addChild(mask,2)

                local noHadBg = CCSprite:createWithSpriteFrameName("superEquipLockBg.png")
                noHadBg:setAnchorPoint(ccp(0.5,0.5))
                noHadBg:setPosition(getCenterPoint(mask))
                mask:addChild(noHadBg)

                local size = 25
                if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                    size = 20
                end
                local noHadLb = GetTTFLabel(getlocal("superEquip_noHad"),G_t11)
                noHadLb:setAnchorPoint(ccp(0.5,0.5))
                noHadLb:setPosition(getCenterPoint(noHadBg))
                noHadBg:addChild(noHadLb)
                noHadLb:setColor(G_PropertyColor21)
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

function superEquipBookDialog:tabClickColor(idx)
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
function superEquipBookDialog:tabClick(idx)
    self:tabClickColor(idx)
    self:doUserHandler()
    for i=1,6 do
        if(i==idx+1)then
            if(self.tvTab[i]~=nil)then
                self.tvTab[i]:setPosition(ccp(20,33))
                self.tvTab[i]:setVisible(true)
            end
        else
            if(self.tvTab[i]~=nil)then
                self.tvTab[i]:setPosition(ccp(999333,0))
                self.tvTab[i]:setVisible(false)
            end
        end
    end
end

--用户处理特殊需求,没有可以不写此方法
function superEquipBookDialog:doUserHandler()

end

function superEquipBookDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function superEquipBookDialog:dispose()

    G_displayAllCommonDialog()

    self.allBookTabs=nil
    self.bookTabsColor12=nil
    self.bookTabsColor3=nil
    self.bookTabsColor4=nil
    self.bookTabsColor5=nil
    self.btnColorTb = nil

    self.tvTab = nil

    self=nil
end