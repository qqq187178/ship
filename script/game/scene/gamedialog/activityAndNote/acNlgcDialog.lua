acNlgcDialog=commonDialog:new()

function acNlgcDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1

    G_ap("public/acPdd", 1)
    return nc
end

function acNlgcDialog:resetTab()
  local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         local sc=1.05
         tabBtnItem:setScale(sc)
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*0.5*sc+5,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*1.5*sc+10,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end

         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acNlgcDialog:initTableView()
  if self.panelLineBg then
      self.panelLineBg:setVisible(false)
  end
  
  local function callback( ... )
    --return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callback)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,400),nil)

  --self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
    --self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20,G_VisibleSize.height-105))
  self:tabClick(0,false)
  
end
function acNlgcDialog:tabClick(idx,isEffect)
    if(isEffect)then
      PlayEffect(audioCfg.mouseClick)
    end

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.nlgc then
          acNlgcVoApi:updateData(sData.data.nlgc) 
          if self.bgLayer==nil then
            do return end
          end
          for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
              v:setEnabled(false)
              self.selectedTabIndex=idx
            else
              v:setEnabled(true)
            end
          end
          local function callFun()
              self:tabClick(1,false)
          end
          if(idx==0)then
            if(self.acTab1==nil)then
              self.acTab1=acNlgcTab1:new(callFun)
              self.layerTab1=self.acTab1:init(self.layerNum)
              self.bgLayer:addChild(self.layerTab1)
            end
            if self.layerTab1 then
              self.acTab1:updateUI()
              self.layerTab1:setPosition(ccp(0,0))
              self.layerTab1:setVisible(true)
            end
            if self.layerTab2 then
              self.layerTab2:setPosition(ccp(999333,0))
              self.layerTab2:setVisible(false)
            end
          elseif(idx==1)then
            if(self.acTab2==nil)then
              self.acTab2=acNlgcTab2:new()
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
    socketHelper:nlgc_refresh(realSwitchSubTab)
end

function acNlgcDialog:update()
    if self.acTab1 and self.acTab1.updateUI then
      self.acTab1:updateUI()
    end
    if self.acTab2 and self.acTab2.updateUI then
      self.acTab2:updateUI()
    end
end

function acNlgcDialog:fastTick()
    -- if self.acTab1 and self.acTab1.fastTick then
    --     self.acTab1:fastTick()
    -- end
end

function acNlgcDialog:tick()
  local vo=acNlgcVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    else
        -- if self.acTab1 and self.acTab1.tick then
        --   self.acTab1:tick()
        -- end
    end
end
function acNlgcDialog:dispose()
    G_rp("public/acPdd", 1)
end
