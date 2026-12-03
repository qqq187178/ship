
-- 王者之争 商店和最终排行奖励
kingBattleShopDialog=commonDialog:new()

function kingBattleShopDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectedTabIndex = 0
    nc.btnLayerNum = 5

    G_ap("public/kingBattle/kingBattleImage2")

    return nc
end

function kingBattleShopDialog:resetTab()
    local index=0
    local posXTb = G_getIconSequencePosx(2,(G_SW-20)/3,G_SW/2,3)
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(posXTb[k],self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    local bgSp = G_addSp_noPlist(self.bgLayer, "public/kingBattle/kingBattle_banner5.jpg", ccp(0,G_SH-76), {anchorCcp=ccp(0,1), childNum=0})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-35,G_SH-180), 4, "kingBattle_shopInfo",{touchNum=9,anchorCcp=ccp(0.5,0.5), paramTb={}, childNum=1})
end

function kingBattleShopDialog:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:switchTab(idx+1)
end

function kingBattleShopDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleShopDialogTab1"
                self.tab1=kingBattleShopDialogTab1:new(1)
                self.layerTab1=self.tab1:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab1)
            end
            showTab()
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleShopDialogTab2"
                self.tab2=kingBattleShopDialogTab1:new(2)
                self.layerTab2=self.tab2:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab2)
            end
            showTab()
        end
    elseif(tabType==3)then
        if(self.tab3==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleShopDialogTab2"
                self.tab3=kingBattleShopDialogTab2:new()
                self.layerTab3=self.tab3:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab3)
            end
            showTab()
        end
    end

    for i=1,3 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function kingBattleShopDialog:tick()
end

function kingBattleShopDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function kingBattleShopDialog:dispose()

    G_displayAllCommonDialog()

    for i=1,3 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end

    self.bgLayer = nil
    self = nil

    G_rp("public/kingBattle/kingBattleImage2")
    G_rj("public/kingBattle/kingBattle_banner5.jpg")
end
