acFFAcDialog=commonDialogSideTab:new()
require "luascript/script/config/gameconfig/mrthlbCfg"
require "luascript/script/config/gameconfig/gpsjCfg"
require "luascript/script/config/gameconfig/dybjjCfg"
require "luascript/script/config/gameconfig/tjlbCfg"

function acFFAcDialog:new(openTab)
    local nc={
        -- funckeys={
        --     {key="mrthlb",switch=base.mrthlb,lv=mrthlbCfg.cfg1.levelLimit}, --switch=base.mrthlb
        --     {key="gpsj",switch=base.gpsjSwitch,lv=gpsjCfg.openLv},
        --     {key="dybjj",switch=base.dybjj,lv=dybjjCfg.levelLimit},
        -- },
        acTab={},
        layerTab={},
    }
    setmetatable(nc,self)
    self.__index=self
    self.lvLimit,self.funckeys=acFFAcVoApi:getLvLimit()
    nc.openTab = openTab
    G_ap("public/acMrthlb/acMrthlb")
    G_ap("public/newYearImages_2021/newYearImages2_2021",1)
    G_ap("public/heroMinister",1)
    G_ap("public/heroMinisterIcon2",1)
    G_ap("public/heroMinisterIcon3",1)
    G_ap("public/heroMinisterIcon4",1)
    G_ap("public/heroMinisterIcon5",1)
    G_ap("public/heroMinisterIcon6",1)
    G_ap("public/heroministerEff1",1)
    G_ap("public/heroministerEff2",1)
    G_ap("public/heroministerEff3",1)

    acFFAcVoApi:cancelRedTip()
    
    return nc
end

function acFFAcDialog:getVoAndRequire()
    self:initfuncKeys(false)
    acFFAcVoApi:updateFunctionKeys()
    acFFAcVoApi:formatActivityListData()
    for k, v in pairs(self.funckeys) do
        if v.switch > 0 and v.switch <= base.serverTime  then
            if v.key == "mrthlb" then
                require"luascript/script/game/gamemodel/activity/acMrthlbVo"
                require"luascript/script/game/gamemodel/activity/acMrthlbVoApi"
                require"luascript/script/game/scene/gamedialog/activityAndNote/acMrthlbDialog"
                require"luascript/script/game/scene/gamedialog/activityAndNote/acMrthlbTab1"
                require"luascript/script/game/scene/gamedialog/activityAndNote/acMrthlbTab2"
                local function ttcallFun(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.mrthlb then
                        local acVo = acFFAcVoApi:getActivityVo("mrthlb")
                        acVo:updateSpecialData(sData.data.mrthlb)
                    end
                end
                if playerVoApi:getPlayerLevel()>=15 then
                    --socketHelper:mrthlb_refresh(ttcallFun)
                end
            elseif v.key == "gpsj" then
                require "luascript/script/game/gamemodel/activity/acGpsjVo"
                require"luascript/script/game/scene/gamedialog/activityAndNote/acGpsjDialog"
                --acGpsjVoApi:requestInitData()
            elseif v.key == "dybjj" then
                require "luascript/script/game/gamemodel/activity/acDybjjVo"
                require"luascript/script/game/scene/gamedialog/activityAndNote/acDybjjDialog"
                local function ttcallFun(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        local acVo = acFFAcVoApi:getActivityVo("dybjj")
                        acVo:updateSpecialData(sData.data.dybjj)
                    end
                end
                if playerVoApi:getPlayerLevel()>=35 then
                    --socketHelper:dybjj_refresh(ttcallFun) --refrsh在dybjjdialog中调用
                end
            elseif v.key == "tjlb" then
                require "luascript/script/game/gamemodel/activity/acTjlbVo"
                require"luascript/script/game/scene/gamedialog/activityAndNote/acTjlbDialog"
            elseif v.key == "dljj" then
                require "luascript/script/game/gamemodel/activity/acDljjVo"
                require"luascript/script/game/scene/gamedialog/activityAndNote/acDljjDialog"
            elseif v.key == "techPlan" then
                require "luascript/script/game/gamemodel/activity/acTechPlanVo"
                require"luascript/script/game/scene/gamedialog/activityAndNote/acTechPlanDialog"
            end
        end
    end
end

function acFFAcDialog:setTopforbidSp()
    local function forbidClick()
        return
    end
    print(self.layerNum)
    self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),forbidClick)
    self.topforbidSp:setTouchPriority(-(self.layerNum-1)*20-14)
    self.topforbidSp:setAnchorPoint(ccp(1,1))
    self.topforbidSp:setContentSize(CCSize(G_SW,250))
    self.topforbidSp:setPosition(G_SW,G_SH)
    self.bgLayer:addChild(self.topforbidSp,9)
    self.topforbidSp:setVisible(false)
end

function acFFAcDialog:doUserHandler()
    self:getVoAndRequire()
    self:setTopforbidSp()
end

function acFFAcDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    --self.titleLabel:setString(getlocal("activity_"..self.tabTb[tabType].."_title"))

    if self.acTab[tabType]==nil then
        local tab
        if(self.tabTb[tabType]=="mrthlb")then
            tab=acMrthlbDialog:new()
        elseif (self.tabTb[tabType]=="gpsj") then
            tab=acGpsjDialog:new()
        elseif (self.tabTb[tabType]=="dybjj") then
            tab=acDybjjDialog:new()
        elseif (self.tabTb[tabType]=="tjlb") then
            tab=acTjlbDialog:new()
        elseif (self.tabTb[tabType]=="dljj") then
            tab=acDljjDialog:new()
        elseif (self.tabTb[tabType]=="techPlan") then
            tab=acTechPlanDialog:new()
        end
        
        self.acTab[tabType]=tab
        self.layerTab[tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self.layerTab[tabType],10)
    end

    for k, v in pairs(self.tabLb) do
        if k == tabType then
            v:setColor(G_tabTitleColorSelected)
        else
            v:setColor(G_tabTitleColorUnselected)
        end
    end

    for k, v in pairs(self.layerTab) do
        if k == tabType then
            v:setPosition(ccp(0,0))
            v:setVisible(true)
        else
            v:setPosition(ccp(999333,0))
            v:setVisible(false)
        end
    end

end

function acFFAcDialog:tick()
    if self.funcNum ~= self:getAcNum() then
        self:close()
    end
    if self and self.bgLayer then
        for k, v in pairs(self.acTab) do
            if v:tick() then
                v:tick()
            end
        end
    end
    local gpsjIdx = nil
    if self.tabTb then
        for k, v in pairs(self.tabTb) do
            if v == "gpsj" then
                gpsjIdx = k
            end
        end
    end
    if gpsjIdx ~= nil and self.allTabs and self.allTabs[gpsjIdx] and G_isNull(self.allTabs[gpsjIdx])==false then
        if acGpsjVoApi:checkHasChoosed(1) == false or acGpsjVoApi:checkCanReward() == true then
            G_addRedPointSp(self.allTabs[gpsjIdx])
        else
            G_removeRedPointSp(self.allTabs[gpsjIdx])
        end
    end
end

function acFFAcDialog:update()
    -- if self.acTab1 then
    --     self.acTab1:updateUI()
    -- end
    -- if self.acTab2 then
    --     self.acTab2:updateUI()
    -- end
end

function acFFAcDialog:dispose()
    if self and self.bgLayer then
        for k, v in pairs(self.acTab) do
            if v:dispose() then
                v:dispose()
            end
        end
    end

    self.tabTb=nil
    self.allTabs=nil
    self=nil

    G_rp("public/acMrthlb/acMrthlb")
    G_rp("public/newYearImages_2021/newYearImages2_2021",2)
    G_rp("public/heroMinister",1,true)
    G_rp("public/heroMinisterIcon2",1,true)
    G_rp("public/heroMinisterIcon3",1,true)
    G_rp("public/heroMinisterIcon4",1,true)
    G_rp("public/heroMinisterIcon5",1,true)
    G_rp("public/heroMinisterIcon6",1,true)
    G_rp("public/heroministerEff1",1,true)
    G_rp("public/heroministerEff2",1,true)
    G_rp("public/heroministerEff3",1,true)
end
