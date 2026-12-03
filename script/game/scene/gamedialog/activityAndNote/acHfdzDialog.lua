acHfdzDialog=commonDialog:new()

function acHfdzDialog:new()
  local nc={}
  setmetatable(nc,self)
  self.__index=self
  self.acTab1=nil
  self.acTab2=nil
  self.layerTab1=nil
  self.layerTab2=nil
  return nc
end

-- function acHfdzDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acHfdzDialog:resetTab()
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
    self.selectedTabIndex = 0
end

function acHfdzDialog:initTableView()
  
  local function callback( ... )
    --return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callback)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,400),nil)

  --self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
    --self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20,G_VisibleSize.height-105))
  self:tabClick(0,false)
end
function acHfdzDialog:tabClick(idx,isEffect)
    if(isEffect)then
      PlayEffect(audioCfg.mouseClick)
    end

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hfdz and self and self.bgLayer then
          acHfdzVoApi:updateData(sData.data.hfdz) 

          for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
              v:setEnabled(false)
              self.selectedTabIndex=idx
            else
              v:setEnabled(true)
            end
          end
          if(idx==0)then
            if(self.acTab1==nil)then
              self.acTab1=acHfdzTab1:new()
              self.layerTab1=self.acTab1:init(self.layerNum)
              self.bgLayer:addChild(self.layerTab1)
            end
            if self.layerTab1 then
              self.acTab1:updateUI()
              self.layerTab1:setPosition(ccp(0,0))
              self.layerTab1:setVisible(true)

              if self.panelLineBg then
                self.panelLineBg:setAnchorPoint(ccp(0.5,0))
                self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-190-180))
                self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 200))
              end
            end
            if self.layerTab2 then
              self.layerTab2:setPosition(ccp(999333,0))
              self.layerTab2:setVisible(false)
            end
          elseif(idx==1)then
            if(self.acTab2==nil)then
              self.acTab2=acHfdzTab2:new()
              self.layerTab2=self.acTab2:init(self.layerNum)
              self.bgLayer:addChild(self.layerTab2)
            end
            if self.layerTab1 then
              self.layerTab1:setPosition(ccp(999333,0))
              self.layerTab1:setVisible(false)
            end
            if self.layerTab2 then
              self.acTab2:updateUI()
              self.layerTab2:setPosition(ccp(0,0))
              self.layerTab2:setVisible(true)

              if self.panelLineBg then
                self.panelLineBg:setAnchorPoint(ccp(0.5,0))
                self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-180))
                self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 15))
              end
            end
          end
        end
    end
    if idx==0 then
      socketHelper:hfdz_refresh(realSwitchSubTab)
    else
      socketHelper:hfdz_refresh2(realSwitchSubTab)
    end
end

function acHfdzDialog:update()
    if self.acTab1 and self.acTab1.updateUI then
      self.acTab1:updateUI()
    end
    if self.acTab2 and self.acTab2.updateUI then
      self.acTab2:updateUI()
    end
end

function acHfdzDialog:tick()
  local vo=acHfdzVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
end
function acHfdzDialog:dispose()
  self.layerTab1=nil
  self.layerTab2=nil
end