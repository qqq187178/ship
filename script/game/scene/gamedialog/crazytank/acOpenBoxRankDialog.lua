-- 集结进攻 排行榜界面
acOpenBoxRankDialog=commonDialog:new()

function acOpenBoxRankDialog:new()
    local nc={
        layerTab1=nil, -- 每日榜
        layerTab2=nil, -- 总榜
        layerTab3=nil, -- 幸运榜

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,
        btnLayerNum=100,

    }
    setmetatable(nc,self)
    self.__index=self
    nc.tabDisplayType = "openBox"
   
    G_ap("public/acBbw/acBbwImages2021")
    G_ap("boatImage/newUI2/newUI_build")
    G_ap("public/acJjjg/acJjjgImages")
    return nc
end

function acOpenBoxRankDialog:initBg()
    local top = G_addSp(self.bgLayer,ccp(G_SW / 2,0),"ac_openBox_rank_top.png",{childNum = 4,anchorCcp = ccp(0.5,1)})
    local top = G_addSp(top,ccp(G_getW(top),G_getH(top)/ 2),"ac_openBox_close.png",{layerNum = self.layerNum,anchorCcp = ccp(1,0.5),callFun = function() 
        self:close()
    end})
end

function acOpenBoxRankDialog:resetTab()
    local index=0
    local sx = 24
    local md = 2
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         local lb = tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
         lb:setColor(ccc3(255,255,255))
         local wh = G_getW(tabBtnItem)
         local x = (k - 1) * (wh + md) + (sx + wh / 2)
         tabBtnItem:setPosition(x,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)

         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acOpenBoxRankDialog:resetForbidLayer()

end

function acOpenBoxRankDialog:initTableView()

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    self.panelLineBg:setOpacity(0)

    -- banner
    G_addSp_noPlist(self.bgLayer, "public/acJjjg/ac_jjjg_bannerRank.jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1)})
    local istr = "ac_kxz_rank_info"
    -- local appear = acJjjgVoApi:getAcVo().appear
    -- if appear > 1 then
    --     istr = "ac_jjjg_v" .. appear .. "_info"
    -- end
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-40, G_SH-185), 4, istr,{touchNum=6, childNum=10, paramTb={{}, {}, {}, {}, {}}})

    self:tabClick(0)
end

function acOpenBoxRankDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        --PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(ccc3(255,255,255))
        end
    end

    callBack()
end

function acOpenBoxRankDialog:hideTabAll()
    for i=1,2,1 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acOpenBoxRankDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end

    local function reqCallFunc(rankInfo)
        self:switchTab(tabType, rankInfo)
    end

    -- if tabType == 3 then -- 幸运榜数据
    --     -- acJjjgVoApi:getLuckyRank(reqCallFunc)
     
    -- elseif tabType == 1 or tabType == 2 then
    --     -- acJjjgVoApi:getRankList(reqCallFunc)
    -- end
    crazytankVoApi:sockRequest("rank.ranklist",{},function () 
        reqCallFunc()
    end)
    -- reqCallFunc()
end

function acOpenBoxRankDialog:switchTab(tabType, rankInfo)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
            if(tabType==1)then
                tab=acOpenBoxRankTab1:new()
            elseif(tabType==2)then
                tab=acOpenBoxRankTab2:new()
            end
        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,2,1 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
                if self["acTab"..tabType].updateUI then
                    self["acTab"..tabType]:updateUI(rankInfo)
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

function acOpenBoxRankDialog:tick()
    if activityVoApi:isStart(crazytankVoApi:getVo()) == false then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,2,1 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acOpenBoxRankDialog:update()

    if self.acTab1 then
        self.acTab1:updateUI()
    end
    if self.acTab2 then
        self.acTab2:updateUI()
    end
    if self.acTab3 then
        self.acTab3:updateUI()
    end
end

function acOpenBoxRankDialog:refreshIconTipVisible()

end

function acOpenBoxRankDialog:dispose()
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("boatImage/newUI2/newUI_build")
    G_rp("public/acJjjg/acJjjgImages")
    G_rj("public/acJjjg/ac_jjjg_bannerRank.jpg")
    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end
    if self.acTab3 then
        self.acTab3:dispose()
    end
    if self.callback then
        self.callback()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.acTab1=nil
    self.acTab2=nil
    self.acTab3=nil    

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
