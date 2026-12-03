acXwlkDialog=commonDialog:new()

function acXwlkDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew

    G_ap("public/acXwlk/acXwlkImage")
    return nc
end

function acXwlkDialog:initTableView()
    
    self.activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-170), " ", G_getLS(20,18), 450, {anchorCcp=ccp(0.5,0.5), childNum=5, lbType="center", lbTypeV="center"})

    local function callBack()
        self:switchLayer()
    end
    acXwlkVoApi:requestInitData(callBack)
end


function acXwlkDialog:tabClick(idx,isEffect)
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

function acXwlkDialog:switchLayer(idx)
    local targetIdx = idx or self.selectedTabIndex

    if G_isNull(self.activeTimeLb) == false then
        local st, et = 0, 0
        if targetIdx < 3 then
            st, et = acXwlkVoApi:getActiveDate()
        else
            st, et = acXwlkVoApi:getDisplayDate()
        end
        local str = getlocal("activity_timeLabel") .. '\n' .. activityVoApi:getActivityTimeStr(st, et)
        self.activeTimeLb:setString(str)
    end

    local tabIdx = targetIdx + 1
    if self["acTab"..tabIdx] == nil then
        local function initHandler(data)
            local td = nil
            if tabIdx == 1 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acXwlkDialogTab1"
                td = acXwlkDialogTab1:new()
            elseif tabIdx == 2 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acXwlkDialogTab2"
                td = acXwlkDialogTab2:new()
            elseif tabIdx == 3 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acXwlkDialogTab3"
                td = acXwlkDialogTab3:new()
            elseif tabIdx == 4 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acXwlkDialogTab4"
                td = acXwlkDialogTab4:new()
            end
            self["acTab"..tabIdx] = td
            self["layerTab"..tabIdx] = self["acTab"..tabIdx]:init(self.layerNum,self,data)
            self.bgLayer:addChild(self["layerTab"..tabIdx])
        end
        if tabIdx == 4 then
            acXwlkVoApi:requestRankList(initHandler)
        else
            initHandler()
        end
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

function acXwlkDialog:tick()
    if self:checkCanRefresh() == true then
        if acXwlkVoApi:canChargeReward() == true then
            self:setIconTipVisibleByIdx(true, 1)
        else
            self:setIconTipVisibleByIdx(false, 1)
        end
        if acXwlkVoApi:canTaskReward() == true then
            self:setIconTipVisibleByIdx(true, 3)
        else
            self:setIconTipVisibleByIdx(false, 3)
        end
    end
    for i=1,4,1 do
        if self["acTab"..i] and self["acTab"..i].tick then
            self["acTab"..i]:tick()
        end
    end
end

function acXwlkDialog:checkShowBlack()
    if self.fobidBlackSp == nil then
        self.fobidBlackSp = G_addScale9Sp(self.bgLayer, ccp(-9999,-9999), "BlackAlphaBg.png", CCRect(9, 9, 1, 1), CCSizeMake(G_SW, G_SH-140), {anchorCcp=ccp(0,0), childNum=20, opacity=255, layerNum=self.layerNum, touchNum=9} )  
        G_addWrapLb(self.fobidBlackSp, ccp(G_SW/2, G_SH/2), getlocal("acOver"), G_t4, 300, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorRedFlower})
    end
    if self.selectedTabIndex < 3 and acXwlkVoApi:checkIsDisplayStatus() == true then
        self.fobidBlackSp:setPosition(0,0)
    else
        self.fobidBlackSp:setPosition(-9999,-9999)
    end
end

function acXwlkDialog:dispose()
    for i=1,4,1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end

    G_ap("public/acXwlk/acXwlkImage")
end