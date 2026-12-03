heroEquipDialog={}

function heroEquipDialog:new(heroVo,callBack)
  local nc={}
  setmetatable(nc,self)
  self.__index=self
  self.tab1=nil
  self.tab2=nil
  self.layerTab1=nil
  self.layerTab2=nil
  self.heroVo=heroVo
  self.callBack=callBack
  require "luascript/script/game/scene/gamedialog/heroDialog/heroEquipSmallDialog"
  require "luascript/script/game/scene/gamedialog/heroDialog/heroEquipDialogTab1"
  require "luascript/script/game/scene/gamedialog/heroDialog/heroEquipDialogTab2"
  G_ap("public/expeditionImage", 1)
  G_ap("public/player/createRoleImage")
  return nc
end

function heroEquipDialog:dispose()
    G_rp("public/expeditionImage")
    G_rp("public/player/createRoleImage")
    for i=1,2 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end
    self.tab1=nil
    self.tab2=nil
    self.layerTab1=nil
    self.layerTab2=nil
end

function heroEquipDialog:init(layerNum)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self:initTableView()
    return self.bgLayer
end

function heroEquipDialog:initTableView()
    self.tab1=nil
    self.tab2=nil
    self.layerTab1=nil
    self.layerTab2=nil

    if self.panel and not tolua.isnull(self.panel) then
        self.panel:removeFromParentAndCleanup(true)
    end
    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0, 0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition(0, 0)
    self.bgLayer:addChild(self.panel)

    self.heroVoList=heroVoApi:getHeroList()
    self.heroVo,self.selectHeroIdx=heroVoApi:getHeroByHid(self.heroVo.hid)
    
    self:initTab()
    self:initUI()
end

function heroEquipDialog:updateUI(heroVo)
    self.heroVo=heroVo
    self:initTableView()
end

function heroEquipDialog:initTab()
    local btnY=G_SH-G_is5x(550,440)
    self.six=self.six or 1

    local btn1=nil
    local btn2=nil

    local function clkTabFun(a,b,tag)
        print("tag, seelf.six...", tag, self.six)
        if tag==self.six then
            return
        end
        self.six=tag
        self:initUI()
        local pic1=self.six==1 and "hero_equip_tabBtn1.png" or "hero_equip_tabBtn2.png"  
        local pic2=self.six==2 and "hero_equip_tabBtn1.png" or "hero_equip_tabBtn2.png"  
        btn1:initWithSpriteFrameName(pic1)
        btn2:initWithSpriteFrameName(pic2)
    end
    local pic1=self.six==1 and "hero_equip_tabBtn1.png" or "hero_equip_tabBtn2.png"
    btn1=G_addSp(self.panel, ccp(G_SW*0.25, btnY), pic1, {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=5, callFun=clkTabFun, tag=1, childNum=10})
    G_addLb(btn1, G_getC(btn1), getlocal("upgrade"), 22, {anchorCcp=ccp(0.5,0.5)})
    local pic2=self.six==2 and "hero_equip_tabBtn1.png" or "hero_equip_tabBtn2.png"
    btn2=G_addSp(self.panel, ccp(G_SW*0.75, btnY), pic2, {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=5, callFun=clkTabFun, tag=2, childNum=10})
    G_addLb(btn2, G_getC(btn2), getlocal("awaken"), 22, {anchorCcp=ccp(0.5,0.5)})
    
end

function heroEquipDialog:initUI()
    local selectHeroIdx=self.selectHeroIdx
    local selectEquipIdx=1
    if(self.six==1)then
        if(self.tab1==nil)then
            if self.tab2 then
              selectHeroIdx=self.tab2.selectHeroIdx
              selectEquipIdx=self.tab2.selectEquipIdx
            end
            self.tab1=heroEquipDialogTab1:new(selectHeroIdx,self.heroVoList,self.callBack, selectEquipIdx)
            self.layerTab1=self.tab1:init(self.layerNum)
            self.panel:addChild(self.layerTab1)

            self:switchTab(1,false)
        else
            self:switchTab(1)
        end
    elseif(self.six==2)then
        if(self.tab2==nil)then
            if self.tab1 then
              selectHeroIdx=self.tab1.selectHeroIdx
              selectEquipIdx=self.tab1.selectEquipIdx
            end
            self.tab2=heroEquipDialogTab2:new(selectHeroIdx,self.heroVoList,self.callBack,selectEquipIdx)
            self.layerTab2=self.tab2:init(self.layerNum)
            self.panel:addChild(self.layerTab2)
            self:switchTab(2,false)
        else
            self:switchTab(2)
        end
    end
end

function heroEquipDialog:switchTab(type)
    for i=1,2 do
        if(i==type)then
            if(self["layerTab"..i]~=nil)then
                local selectHeroIdx = self.selectHeroIdx
                local selectEquipIdx = self.selectEquipIdx
                if type==1 and self.tab2 then
                    selectHeroIdx=self.tab2.selectHeroIdx
                    selectEquipIdx=self.tab2.selectEquipIdx
                elseif type==2 and self.tab1 then
                    selectHeroIdx=self.tab1.selectHeroIdx
                    selectEquipIdx=self.tab1.selectEquipIdx
                end
                self["tab"..i]:switchHero(selectHeroIdx, selectEquipIdx)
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

function heroEquipDialog:tick()
    for i=1,2 do
          if self["tab"..i]~=nil and self["tab"..i].tick and self.six+1==i then
            self["tab"..i]:tick()
        end
    end
end
