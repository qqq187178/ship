-- 活动 擦拭神像 主界面
acCssxDialog=commonDialog:new()

function acCssxDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew

    G_ap("public/acCssx/acCssxImage")
    return nc
end

function acCssxDialog:initTableView()
    local function rCallBack()
        self:switchLayer()
    end
    acCssxVoApi:requestGet(rCallBack)
end


function acCssxDialog:tabClick(idx,isEffect)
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

function acCssxDialog:switchLayer(idx)
    local targetIdx = idx or self.selectedTabIndex

    local tabIdx = targetIdx + 1
    local isInitFlag = false
    if self["acTab"..tabIdx] == nil then
        local function initHandler()
            local td = nil
            if tabIdx == 1 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acCssxDialogTab1"
                td = acCssxDialogTab1:new()
            elseif tabIdx == 2 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acCssxDialogTab2"
                td = acCssxDialogTab2:new()
            end
            self["acTab"..tabIdx] = td
            self["layerTab"..tabIdx] = self["acTab"..tabIdx]:init(self.layerNum,self)
            self.bgLayer:addChild(self["layerTab"..tabIdx])

            isInitFlag = true
        end
        initHandler()
    end

    for k,v in pairs(self.allTabs) do
        if self["layerTab"..k] then
            if (k - 1) == targetIdx then
                local function rCallBack()
                    self["layerTab"..k]:setPosition(ccp(0,0))
                    self["layerTab"..k]:setVisible(true)

                    if isInitFlag == false then
                        -- 抽奖页签，需要刷新道具数量
                        if targetIdx == 0 and self["acTab"..k] and self["acTab"..k].initLotteryBtn then
                            self["acTab"..k]:initLotteryBtn()
                        end
                        -- 任务页签，需要刷新任务进度
                        if targetIdx == 1 and self["acTab"..k] and self["acTab"..k].refreshTv then
                            self["acTab"..k]:refreshTv()
                        end
                    end
                end
                rCallBack()
            else
                self["layerTab"..k]:setPosition(ccp(999333,0))
                self["layerTab"..k]:setVisible(false)
            end
        end
    end

    -- self:checkShowBlack()
end

function acCssxDialog:tick()
    if self:checkCanRefresh() == true then
        if acCssxVoApi:checkTaskCanReward() == true then
            self:setIconTipVisibleByIdx(true, 2)
        else
            self:setIconTipVisibleByIdx(false, 2)
        end
    end
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].tick then
            self["acTab"..i]:tick()
        end
    end
end

function acCssxDialog:dispose()
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end

    G_rp("public/acCssx/acCssxImage")
end