acLmzjDialog=commonDialog:new()

function acLmzjDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew
    nc.btnLayerNum = 6

    G_ap("public/acQsjc/acQsjc")
    G_ap("public/acLmzj/acLmzj")
    G_ap("public/acDouble12/acDouble12")
    G_ap("public/shipFormation/acMining")
    G_ap("public/shipFormation/shipFormationImage")
    G_ap("public/shipFormation/shipFormationImage2")
    return nc
end

function acLmzjDialog:initTableView()
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.lmzj then
                acLmzjVoApi:updateData(sData.data.lmzj)
                self:switchLayer()
            end
        end
    end
    socketHelper:lmzj_refresh(reqCallBack)
end

function acLmzjDialog:tabClick(idx,isEffect)
    if(isEffect)then
        PlayEffect(audioCfg.mouseClick)
    end

    local function realSwitchSubTab()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
        self:switchLayer(idx)
    end
    realSwitchSubTab()
end

function acLmzjDialog:switchLayer(idx)
    local targetIdx = idx or self.selectedTabIndex

    local tabIdx = targetIdx + 1
    if self["acTab"..tabIdx] == nil then
        local function initHandler(data)
            local td = nil
            if tabIdx == 1 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acLmzjTab1"
                td = acLmzjTab1:new()
            elseif tabIdx == 2 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acLmzjTab2"
                td = acLmzjTab2:new()
            end
            self["acTab"..tabIdx] = td
            self["layerTab"..tabIdx] = self["acTab"..tabIdx]:init(self.layerNum,self,data)
            self.bgLayer:addChild(self["layerTab"..tabIdx],5)
        end
        initHandler()
    end

    for k,v in pairs(self.allTabs) do
        if self["layerTab"..k] then
            if (k - 1) == targetIdx then
                self["layerTab"..k]:setPosition(ccp(0,0))
                self["layerTab"..k]:setVisible(true)
            else
                self["layerTab"..k]:setPosition(ccp(999333,0))
                self["layerTab"..k]:setVisible(false)
            end
        end
    end

end

function acLmzjDialog:tick()
    -- local cfg = acLmzjVoApi:getCfg()
    -- self:setNewIconTipVisibleByIdx(false, 2)
    -- if cfg then
    --     for k, v in pairs(cfg.task) do
    --         local taskState,getNum = acLmzjVoApi:getTaskState(v.index)
    --         if taskState == 1 then
    --             self:setNewIconTipVisibleByIdx(true, 2)
    --             break
    --         end
    --     end
    -- end
end

function acLmzjDialog:fastTick(dt)
    if self.acTab1 and self.acTab1.fastTick then
        self.acTab1:fastTick(dt)
    end
end

function acLmzjDialog:updateUI()
    if self:checkCanRefresh() == true then
        for i=1,2,1 do
            if self["acTab"..i] and self["acTab"..i].updateUI then
                self["acTab"..i]:updateUI()
            end
        end
    end
end

function acLmzjDialog:dispose()
    local vo = acLmzjVoApi:getAcVo()
    if vo then
        vo.getWayItemIdx = nil
    end
    G_ap("public/acQsjc/acQsjc")
    G_rp("public/acLmzj/acLmzj")
    G_rp("public/acDouble12/acDouble12")
    G_rp("public/shipFormation/acMining")
    G_rp("public/shipFormation/shipFormationImage")
    G_rp("public/shipFormation/shipFormationImage2")
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end
end