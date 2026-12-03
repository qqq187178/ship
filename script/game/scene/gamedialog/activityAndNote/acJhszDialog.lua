-- 活动 进化骰子 主界面
acJhszDialog=commonDialog:new()

function acJhszDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew
    G_ap("public/acJhsz/acJhszImage")
    G_ap("public/acJhsz/acJhszEffImage")
    return nc
end

function acJhszDialog:initTableView()
    G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "acJhsz_banner.png", {noTouch=true,anchorCcp=ccp(0.5,1),childNum=0})
    
    local function cb()
        self:switchLayer()
    end
    acJhszVoApi:requestInit(cb)

    local paramTb = {}
    paramTb[3] = {acJhszVoApi:getCfg("points")[2], acJhszVoApi:getCfg("points")[1]}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-15, G_SH-180), 4, "acJhsz_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=30})
end


function acJhszDialog:tabClick(idx,isEffect)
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

function acJhszDialog:switchLayer(idx)
    local targetIdx = idx or self.selectedTabIndex

    local tabIdx = targetIdx + 1
    if self["acTab"..tabIdx] == nil then
        local function initHandler()
            local td = nil
            if tabIdx == 1 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acJhszDialogTab1"
                td = acJhszDialogTab1:new()
            elseif tabIdx == 2 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acJhszDialogTab2"
                td = acJhszDialogTab2:new()
            elseif tabIdx == 3 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acJhszDialogTab3"
                td = acJhszDialogTab3:new()
            end
            self["acTab"..tabIdx] = td
            self["layerTab"..tabIdx] = self["acTab"..tabIdx]:init(self.layerNum,self)
            self.bgLayer:addChild(self["layerTab"..tabIdx])
        end
        initHandler()
    end

    for k,v in pairs(self.allTabs) do
        if self["layerTab"..k] then
            if (k - 1) == targetIdx then
                local function rCallBack()
                    self["layerTab"..k]:setPosition(ccp(0,0))
                    self["layerTab"..k]:setVisible(true)
                    if targetIdx == 2 and self["acTab"..k] and self["acTab"..k].refreshShow then
                        self["acTab"..k]:refreshShow()
                    end
                end
                if targetIdx == 2 then
                    acJhszVoApi:requestRank(rCallBack)
                else
                    rCallBack()
                end
            else
                self["layerTab"..k]:setPosition(ccp(999333,0))
                self["layerTab"..k]:setVisible(false)
            end
        end
    end

    -- self:checkShowBlack()
end

function acJhszDialog:tick()
    if self:checkCanRefresh() == true then
        -- if acFsjnlVoApi:getRechargeCanRewardNum() > 0 then
        --     self:setIconTipVisibleByIdx(true, 1)
        -- else
        --     self:setIconTipVisibleByIdx(false, 1)
        -- end
        -- if acFsjnlVoApi:checkTaskCanReward() == true then
        --     self:setIconTipVisibleByIdx(true, 2)
        -- else
        --     self:setIconTipVisibleByIdx(false, 2)
        -- end
    end
    for i=1,3,1 do
        if self["acTab"..i] and self["acTab"..i].tick then
            self["acTab"..i]:tick()
        end
    end
end

function acJhszDialog:dispose()
    for i=1,3,1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end

    G_rp("public/acJhsz/acJhszImage")
end