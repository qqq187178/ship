homeBuildUpgradeDialog=commonDialog:new()

function homeBuildUpgradeDialog:new(bid,layerNum,isShowPoint,taskFinishNeedLv)
    local nc={
        layerTab1=nil,
        tankTab1=nil,
    }
    setmetatable(nc,self)
    self.__index=self
   
    nc.btnLayerNum=100
    nc.bid=bid
    nc.layerNum=layerNum
    nc.isShowPoint=isShowPoint --任务跳转过来之后显示指引
    nc.taskFinishNeedLv=taskFinishNeedLv --人物跳转过来之后，达到要求后关闭界面

    return nc
end

function homeBuildUpgradeDialog:initTableView()
    require "luascript/script/componet/buildCommon3"

    if self.panelLineBg then
       self.panelLineBg:setVisible(false)
    end

    local function closeFun()
        self:close()
    end
    self.tankTab1=buildCommon3:new(nil,nil,closeFun)
    self.layerTab1=self.tankTab1:init(self.layerNum,self.bid,self.isShowPoint,self.taskFinishNeedLv)
    self.bgLayer:addChild(self.layerTab1,10)
end

function homeBuildUpgradeDialog:tick()
    if self and self.bgLayer then
        local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
        if self.isShowPoint == true and self.taskFinishNeedLv and bvo.level >= self.taskFinishNeedLv then
          self:close()
          do return end
        end
        if self.tankTab1 and self.tankTab1.tick then
            self.tankTab1:tick()
        end
    end
end

function homeBuildUpgradeDialog:dispose()
    if self.tankTab1 then
        self.tankTab1:dispose()
    end

    self.layerTab1=nil
    
    self.tankTab1=nil
end


function homeBuildUpgradeDialog:doSendOnClose()
    if buildingVoApi:getMovingBuildId() then
        mainUI:showMoveUi()
    end
end












