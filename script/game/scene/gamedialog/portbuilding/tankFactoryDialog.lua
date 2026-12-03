tankFactoryDialog=commonDialog:new()

function tankFactoryDialog:new(bid,layerNum,isShowPoint,taskFinishNeedLv,btnIdx)
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        tankTab1=nil,
        tankTab2=nil,
        tankTab3=nil,
    }
    setmetatable(nc,self)
    self.__index=self
   
    self.btnLayerNum=100
    self.bid=bid
    self.btnIdx=btnIdx or 0
    self.layerNum=layerNum
    self.isShowPoint=isShowPoint --任务跳转过来之后显示指引
    self.taskFinishNeedLv=taskFinishNeedLv --人物跳转过来之后，达到要求后关闭界面

    return nc
end

-- function tankFactoryDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function tankFactoryDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(119,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         tabBtnItem:setPosition(320,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)

         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

function tankFactoryDialog:resetForbidLayer()
    
end

function tankFactoryDialog:initTableView()
    require "luascript/script/componet/buildCommon3"
    require "luascript/script/componet/makeTankCommon"
    require "luascript/script/game/scene/gamedialog/portbuilding/makeTankTab3"

    if self.panelLineBg then
       self.panelLineBg:setVisible(false)
    end

    if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkIfOpenTankFactooryDialog then
        newGuidMgr:checkIfOpenTankFactooryDialog()
    elseif littleHelperGuide and littleHelperGuide.isGuiding then
        littleHelperGuide:toNextStep()
    end

    local alienTechOpenLv=base.alienTechOpenLv or alienTechCfg.openlevel
    if base.alien==1 and base.richMineOpen==1 and playerVoApi:getPlayerLevel()>=alienTechOpenLv then
        if alienTechVoApi and alienTechVoApi.getFlag and alienTechVoApi:getFlag()==-1 and alienTechVoApi.getTechData then
            local function refreshTv()
                self:tabClick(self.btnIdx)
            end
            alienTechVoApi:getTechData(refreshTv)
            do return end
        end
    end
    

    local function callFun()
        self:tabClick(self.btnIdx)
    end

    if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkIfOpenTankFactooryDialog then
      hcgcVoApi:reqData(callFun)
    else
      callFun()
    end
end

function tankFactoryDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self:getDataByIdx(idx+1)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end

    if idx==0 then
        local ctb={
            {taskType="jq6", parent=self.bgLayer, posTb=ccp(G_SW*0.5, G_SH-120)},
        }
        G_checkTaskGuide(ctb)
    end
end

function tankFactoryDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function tankFactoryDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function tankFactoryDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["tankTab"..tabType]==nil then
      local tab
      if(tabType==1)then 
        tab=buildCommon3:new()
        self.layerTab1=tab:init(self.layerNum,self.bid,self.isShowPoint,self.taskFinishNeedLv)
      elseif(tabType==2)then
        tab=makeTankCommon:new()
        local function tabClkFun()
            self:tabClick(2)
        end
        self.layerTab2=tab:init(self.layerNum, self.bid, tabClkFun)
      else
        tab=makeTankTab3:new()
        local function tabClkFun()
            self:tabClick(1)
        end
        self.layerTab3=tab:init(self.layerNum, self.bid, tabClkFun)
      end
      self["tankTab"..tabType]=tab
      self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,3 do
      if(i==tabType)then
        if(self["layerTab"..i]~=nil)then
          self["layerTab"..i]:setPosition(ccp(0,0))
          self["layerTab"..i]:setVisible(true)
          if self["tankTab"..tabType].updateUI then
              self["tankTab"..tabType]:updateUI()
          end
        end
      else
        if(self["layerTab"..i]~=nil)then
          self["layerTab"..i]:setPosition(ccp(999333,0))
          self["layerTab"..i]:setVisible(false)
        end
      end
    end
end

function tankFactoryDialog:tick()
    if self and self.bgLayer then
        local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
        if self.isShowPoint == true and self.taskFinishNeedLv and bvo.level >= self.taskFinishNeedLv then
          self:close()
          do return end
        end
        for i=1,3 do
            if self["tankTab"..i]~=nil and self["tankTab"..i].tick then
                self["tankTab"..i]:tick()
            end
        end
    end
end

function tankFactoryDialog:dispose()
    if self.tankTab1 then
        self.tankTab1:dispose()
    end
    if self.tankTab2 then
        self.tankTab2:dispose()
    end
    if self.tankTab3 then
        self.tankTab3:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.tankTab1=nil
    self.tankTab2=nil
    self.tankTab3=nil
end
