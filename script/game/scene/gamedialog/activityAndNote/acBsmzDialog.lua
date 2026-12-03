acBsmzDialog=commonDialog:new()

function acBsmzDialog:new()
  local nc={}
  setmetatable(nc,self)
  self.__index=self
  self.acTab1=nil
  self.acTab2=nil
  self.layerTab1=nil
  self.layerTab2=nil
  return nc
end

function acBsmzDialog:resetTab()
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

function acBsmzDialog:initTableView()
  
  local function callback( ... )
    --return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callback)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,400),nil)

  self:tabClick(0,false)
end
function acBsmzDialog:tabClick(idx,isEffect)
    if(isEffect)then
      PlayEffect(audioCfg.mouseClick)
    end

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.bsmz then
          acBsmzVoApi:updateData(sData.data.bsmz) 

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
              self.acTab1=acBsmzTab1:new()
              self.layerTab1=self.acTab1:init(self.layerNum)
              self.bgLayer:addChild(self.layerTab1)
            end
            if self.layerTab1 then
              self.layerTab1:setPosition(ccp(0,0))
              self.layerTab1:setVisible(true)
               if self.acTab1 and self.acTab1.updateUI then
                  self.acTab1:updateUI()
              end
            end
            if self.layerTab2 then
              self.layerTab2:setPosition(ccp(999333,0))
              self.layerTab2:setVisible(false)
            end
          elseif(idx==1)then
            if(self.acTab2==nil)then
              self.acTab2=acBsmzTab2:new()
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
            end
          end
        end
    end
    if idx==0 then
      socketHelper:bsmz_refresh(realSwitchSubTab)
    else
      socketHelper:bsmz_rankList(realSwitchSubTab)
    end
end

function acBsmzDialog:gotoTab1()
    self:tabClick(0)
end

function acBsmzDialog:fastTick()
    if self.acTab1 and self.acTab1.fastTick then
        self.acTab1:fastTick()
    end
end

function acBsmzDialog:tick()
  local vo=acBsmzVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    else
      if self.isToday~=G_isToday(vo.t) then
          self.isToday=G_isToday(vo.t)
          if self.acTab1 then
            self.acTab1:updateUI()
          end
          if self.acTab2 then
            self.acTab2:updateUI()
          end
      end
    end
end
function acBsmzDialog:dispose()
  self.layerTab1=nil
  self.layerTab2=nil
end