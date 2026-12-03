acDbzbDialog=commonDialog:new()

function acDbzbDialog:new(callBack)
  local nc={}
  nc.callBack = callBack
  setmetatable(nc,self)
  self.__index=self
  self.acTab1=nil
  self.acTab2=nil
  self.acTab3=nil
  self.layerTab1=nil
  self.layerTab2=nil
  self.layerTab3=nil

  G_ap("public/acXytz/acXytzImages")
  G_ap("public/acdbzb/acdbzb")
  G_ap("public/acPlaneGame/acPlaneGame2")

  return nc
end

function acDbzbDialog:dispose()
  G_rp("public/acXytz/acXytzImages")
  G_rp("public/acPlaneGame/acPlaneGame2")
  G_rp("public/acdbzb/acdbzb")

  if self.callback then
    self.callback()
  end
  self.acTab1=nil
  self.acTab2=nil
  self.acTab3=nil
  self.layerTab1=nil
  self.layerTab2=nil
  self.layerTab3=nil
end

function acDbzbDialog:resetTab()
  local index=0
    for k,v in pairs(self.allTabs) do
          local  tabBtnItem=v
          if index==0 then
              tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
          elseif index==1 then
              tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
          elseif index==2 then
              tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
          end

          if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
          end
          index=index+1
    end
    self.selectedTabIndex = 0
end

function acDbzbDialog:initTableView()
  if self.panelLineBg then
      self.panelLineBg:setVisible(false)
  end

  self:tabClick(0,false)
end
function acDbzbDialog:tabClick(idx,isEffect)
  local function gotoFun(idx)
    self:tabClick(idx)
  end
    local function callFun()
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
          self:tabClickColor(idx)
        end
        local tabIndex = idx+1
        local isNewAdd = false
        if self["acTab"..tabIndex] == nil then
          if idx == 0 then
            self.acTab1=acDbzbTab1:new(gotoFun)
          elseif idx == 1 then
            self.acTab2=acDbzbTab2:new(gotoFun)
          elseif idx == 2 then
            self.acTab3=acDbzbTab3:new(gotoFun)
          end
          self["layerTab"..tabIndex]=self["acTab"..tabIndex]:init(self.layerNum,self)
          self.bgLayer:addChild(self["layerTab"..tabIndex])
          isNewAdd = true
        end
        for i=1,3 do
          if i == tabIndex then
            self["layerTab"..i]:setPosition(ccp(0,0))
            self["layerTab"..i]:setVisible(true)
            if isNewAdd == false and self["acTab"..i] and self["acTab"..i].updateUI then
              self["acTab"..i]:updateUI()
            end
            if i==1 and self.acTab1 and self.acTab1.initUI then
                self.acTab1:initUI()
            end
          elseif self["layerTab"..i] then
            self["layerTab"..i]:setPosition(ccp(999333,0))
            self["layerTab"..i]:setVisible(false)
          end
        end
        self:update()
    end
    
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            acDbzbVoApi:updateData(sData.data.dbzb)
            callFun()
        end
    end

    socketHelper:dbzb_refresh(callback)
end

function acDbzbDialog:update(updateCurTb)
   
end

function acDbzbDialog:tick()
  local vo=acDbzbVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    else
        self:setNewIconTipVisibleByIdx(acDbzbVoApi:canReward_tab2(), 2)
        self:setNewIconTipVisibleByIdx(acDbzbVoApi:canReward_tab3(), 3)
    end
end

