acYlcDialog=commonDialog:new()

function acYlcDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew

    G_ap("public/acYlc/acYlc")
    G_ap("public/acYlc/acYlcAni1")
    G_ap("public/acYlc/acYlcAni2")

    return nc
end

function acYlcDialog:initTableView()
    local vo = acYlcVoApi:getAcVo()
    local cfg = acYlcVoApi:getCfg()
    
    self.oph = math.floor((base.serverTime - G_getWeeTs(base.serverTime))/3600)
    local timeLabel=GetTTFLabel(getlocal("activity_timeLabel") .. " :"..activityVoApi:getActivityTimeStr(vo.st,vo.et),G_getLS(20,16))
    timeLabel:setColor(ccc3(101,227,254))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2,G_SH - 176))
    self.bgLayer:addChild(timeLabel,5)

    self.timeLabel = timeLabel

    -- local function callBack()
    --     self:switchLayer()
    -- end
    -- acXwlkVoApi:requestInitData(callBack)

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.ylc then
            acYlcVoApi:updateData(sData.data.ylc)
            self:switchLayer()
        end
    end
    socketHelper:acYlc_get(realSwitchSubTab)

    local function refreshListener(event,data)
        self:refresh()
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("acYlc.refresh",self.refreshListener)
end

function acYlcDialog:tabClick(idx,isEffect)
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

function acYlcDialog:switchLayer(idx)
    local targetIdx = idx or self.selectedTabIndex

    local tabIdx = targetIdx + 1
    if self["acTab"..tabIdx] == nil then
        local function initHandler(data)
            local td = nil
            if tabIdx == 1 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYlcDialogTab1"
                td = acYlcDialogTab1:new()
            elseif tabIdx == 2 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYlcDialogTab2"
                td = acYlcDialogTab2:new()
            end
            self["acTab"..tabIdx] = td
            self["layerTab"..tabIdx] = self["acTab"..tabIdx]:init(self.layerNum,self,data)
            self.bgLayer:addChild(self["layerTab"..tabIdx])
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

    self:checkShowBlack()
end

function acYlcDialog:tick()
    local curh = math.floor((base.serverTime - G_getWeeTs(base.serverTime))/3600)
    local vo = acYlcVoApi:getAcVo()
    local cfg = acYlcVoApi:getCfg()

    for k, v in pairs(cfg.resetting) do
        if self.oph < v and curh >= v then
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.ylc then
                    acYlcVoApi:updateData(sData.data.ylc)
                    self:refresh(true,true)
                    self.oph = math.floor((base.serverTime - G_getWeeTs(base.serverTime))/3600)
                end
            end
            socketHelper:acYlc_get(realSwitchSubTab)
        end
    end
end

function acYlcDialog:refresh(needAni)
    if self:checkCanRefresh() == true then
        for i=1,2,1 do
            if self["acTab"..i] and self["acTab"..i].refresh then
                self["acTab"..i]:refresh(needAni)
            end
        end
    end
end

function acYlcDialog:checkShowBlack()
    -- if self.fobidBlackSp == nil then
    --     self.fobidBlackSp = G_addScale9Sp(self.bgLayer, ccp(-9999,-9999), "BlackAlphaBg.png", CCRect(9, 9, 1, 1), CCSizeMake(G_SW, G_SH-140), {anchorCcp=ccp(0,0), childNum=20, opacity=255, layerNum=self.layerNum, touchNum=9} )  
    --     G_addWrapLb(self.fobidBlackSp, ccp(G_SW/2, G_SH/2), getlocal("acOver"), G_t4, 300, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorRedFlower})
    -- end
    -- if self.selectedTabIndex < 3 and acXwlkVoApi:checkIsDisplayStatus() == true then
    --     self.fobidBlackSp:setPosition(0,0)
    -- else
    --     self.fobidBlackSp:setPosition(-9999,-9999)
    -- end
end

function acYlcDialog:dispose()
    if self and self.refreshListener then
        eventDispatcher:removeEventListener("acYlc.refresh",self.refreshListener)
    end
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end
    G_rp("public/acYlc/acYlc")
    G_rp("public/acYlc/acYlcAni1")
    G_rp("public/acYlc/acYlcAni2")
end