-- 集结进攻 排行榜界面
acJjjgRankDialog=commonDialog:new()

function acJjjgRankDialog:new(callBack)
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

    nc.callback=callBack
   
    G_ap("public/acBbw/acBbwImages2021")

    return nc
end

function acJjjgRankDialog:resetTab()
    local index=0
    local xTb = {G_SW/2-210, G_SW/2, G_SW/2+210}
    local vo=acJjjgVoApi:getAcVo()
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        local sc=1.05
        local tabY = self.bgSize.height-tabBtnItem:getContentSize().height/2-80
        if vo and vo.version == 3 then
            tabY = self.bgSize.height-tabBtnItem:getContentSize().height/2-70
        end
        tabBtnItem:setScale(sc)
        tabBtnItem:setPosition(xTb[k], tabY)

        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 0
end

function acJjjgRankDialog:resetForbidLayer()

end

function acJjjgRankDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    self.panelLineBg:setOpacity(0)

    -- banner
    G_addSp_noPlist(self.bgLayer, "public/acJjjg/ac_jjjg_bannerRank.jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=9})
    local istr = "ac_jjjg_info"
    local activeProp=FormatItem(acJjjgVoApi:getAcCfg("activeProp"))[1]
    -- local appear = acJjjgVoApi:getAcVo().appear
    -- if appear > 1 then
    --     istr = "ac_jjjg_v" .. appear .. "_info"
    -- end
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-40, G_SH-185), 9, istr,{touchNum=6, childNum=10, paramTb={{activeProp.name}, {activeProp.name}, {}, {}, {acJjjgVoApi:getAcCfg("gem")}}})

    self:tabClick(0)
end

function acJjjgRankDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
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
        end
    end

    callBack()
end

function acJjjgRankDialog:hideTabAll()
    for i=1,3,1 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acJjjgRankDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end

    local function reqCallFunc(rankInfo)
        self:switchTab(tabType, rankInfo)
    end

    if tabType == 3 then -- 幸运榜数据
        acJjjgVoApi:getLuckyRank(reqCallFunc)
    elseif tabType == 1 or tabType == 2 then
        acJjjgVoApi:getRankList(reqCallFunc)
    end
end

function acJjjgRankDialog:switchTab(tabType, rankInfo)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
            if(tabType==1)then
                tab=acJjjgRankTab1:new()
            elseif(tabType==2)then
                tab=acJjjgRankTab2:new()
            elseif(tabType==3)then
                tab=acJjjgRankTab3:new()            
            end
        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,3,1 do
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

function acJjjgRankDialog:tick()
    if acJjjgVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,3,1 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acJjjgRankDialog:update()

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

function acJjjgRankDialog:refreshIconTipVisible()

end

function acJjjgRankDialog:dispose()
    G_rp("public/acBbw/acBbwImages2021")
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
