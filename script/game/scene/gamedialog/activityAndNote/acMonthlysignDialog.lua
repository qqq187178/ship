acMonthlysignDialog=commonDialog:new()
function acMonthlysignDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.freeTab = nil
    self.freeLayer = nil
    self.payTab = nil
    self.payLayer = nil

    return nc
end

function acMonthlysignDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end 
         index=index+1
    end
    self:tabClick(0)
end

--点击tab页签 idx:索引
function acMonthlysignDialog:tabClick(idx)
    if newGuidMgr:isNewGuiding() then --新手引导
      do
          return
      end
    end
    PlayEffect(audioCfg.mouseClick)

    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
         else
            v:setEnabled(true)
         end
    end
    
    if idx==1 then
        if self.freeLayer ~= nil then
            self.freeLayer:setVisible(false)
            self.freeLayer:setPosition(ccp(999999,0))
        end

        if self.payLayer==nil then
            self.payTab=acMonthlysignPay:new()
            self.payLayer=self.payTab:init(self.layerNum)
            self.bgLayer:addChild(self.payLayer,1)
        else
            self.payLayer:setVisible(true)
        end
        self.payLayer:setPosition(ccp(0,0))
            
    elseif idx==0 then
            
        if self.payLayer~=nil then
            self.payLayer:setVisible(false)
            self.payLayer:setPosition(ccp(999999,0))
        end
        
        if self.freeLayer==nil then
            self.freeTab=acMonthlysignFree:new()
            self.freeLayer=self.freeTab:init(self.layerNum)
            self.bgLayer:addChild(self.freeLayer,1)
        else
             self.freeLayer:setVisible(true)
        end

        self.freeLayer:setPosition(ccp(0,0))
    end
end

function acMonthlysignDialog:doUserHandler()
  -- body
end

function acMonthlysignDialog:update()
  local acVo = acMonthlysignVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    elseif self ~= nil  then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
      if self.payTab then
        self.payTab:update()
      end
      if self.freeTab then
        self.freeTab:update()
      end
    end
    acMonthlysignVoApi:afterUpdate()
  end 
end

function acMonthlysignDialog:dispose()
    if self.payTab~=nil then
        self.payTab:dispose()
    end
    if self.freeTab~=nil then
        self.freeTab:dispose()
    end
    self.payTab = nil
    self.payLayer = nil
    self.freeTab = nil
    self.freeLayer = nil
    self=nil
end





