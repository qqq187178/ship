tankTuningDialog=commonDialog:new()

function tankTuningDialog:new(bid,layerNum,isShowPoint,taskFinishNeedLv,btnIdx)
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
    self.layerNum=layerNum
    self.isShowPoint=isShowPoint --任务跳转过来之后显示指引
    self.taskFinishNeedLv=taskFinishNeedLv --人物跳转过来之后，达到要求后关闭界面

    self.btnIdx=0
    local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
    if buildVo and buildVo.status>0 then 
        self.btnIdx=btnIdx or 0
    end
    return nc
end

-- function tankTuningDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function tankTuningDialog:resetTab()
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

        if buildingVoApi:getBuildiingVoByBId(self.bid).level<1 then
        for k,v in pairs(self.allTabs) do
            v:setVisible(false)
        end
    end

         index=index+1
    end
end

function tankTuningDialog:resetForbidLayer()
    
end

function tankTuningDialog:initTableView()
    require "luascript/script/componet/buildCommon3"
    require "luascript/script/componet/makeTankCommon"
    require "luascript/script/game/scene/gamedialog/portbuilding/makeTankTab3"

    if self.panelLineBg then
       self.panelLineBg:setVisible(false)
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
    self:tabClick(self.btnIdx)
end

function tankTuningDialog:tabClick(idx,isEffect)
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
end

function tankTuningDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function tankTuningDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function tankTuningDialog:switchTab(tabType)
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

function tankTuningDialog:tick()
    if self and self.bgLayer then
        if buildingVoApi:getBuildiingVoByBId(self.bid).level>0 then
            for k,v in pairs(self.allTabs) do
              local  tabBtnItem=v
                tabBtnItem:setVisible(true)
            end
        end

        local alienTechOpenLv=base.alienTechOpenLv or alienTechCfg.openlevel
        if base.alien==1 and base.richMineOpen==1 and playerVoApi:getPlayerLevel()>=alienTechOpenLv then
            if self and self.tv and alienTechVoApi and alienTechVoApi.getFlag and alienTechVoApi:getFlag()==-1 and alienTechVoApi.getTechData then
                local function refreshTv()
                    if self.selectedTabIndex==2 then
                        if self.tv then
                            local recordPoint=self.tv:getRecordPoint()
                            self.tv:reloadData()
                            self.tv:recoverToRecordPoint(recordPoint)
                        end
                    end
                end
                alienTechVoApi:getTechData(refreshTv)
            end
        end
        
        for i=1,3 do
            if self["tankTab"..i]~=nil and self["tankTab"..i].tick then
                self["tankTab"..i]:tick()
            end
        end
    end
end

function tankTuningDialog:dispose()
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
