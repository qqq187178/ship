TDShowAllTowerDialog=commonDialog:new()

function TDShowAllTowerDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    return nc
end

function TDShowAllTowerDialog:showDialog(layerNum)
    G_ap("public/towerDefence/tdBag", 1, true)

    local openDialog=TDShowAllTowerDialog:new()
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(G_SW,G_SH),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,nil,true,layerNum);
    sceneGame:addChild(vd,layerNum)
end

function TDShowAllTowerDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    G_addLb(self.bgLayer, ccp(G_SW*0.5,G_SH-40), getlocal("td_lb12"), G_getLS(25,20), {anchorCcp=ccp(0.5,0.5)})

    local function updateFun()
        if self.tv then
            self.tv:reloadData()
        end
    end
    self.updateFun=updateFun
    eventDispatcher:addEventListener("Event_td_showAllTower",self.updateFun)
    -- G_addSp_noPlist(self.bgLayer, "public/allianceDomain/aD_contentBg.jpg", ccp(0,0), {anchorCcp=ccp(0,0)})

    self.itemW=120
    self.itemH=150
    self.tvW=G_SW
    self.tvH=G_SH-20-90
    local cellH=math.ceil(#towerDefenceCfg.casemateList/5)*(self.itemH)
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,20), self.layerNum+1, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, cellH, 1)

    return self.bgLayer
end

function TDShowAllTowerDialog:tvHandler(cell,idx,cellH)
    for k,v in pairs(towerDefenceCfg.casemateList) do
        local lNum=k%5==0 and 5 or k%5
        local sx=25+(lNum-1)*self.itemW
        local sy=cellH-(math.ceil(k/5)-1)*self.itemH
        local bkgSp=G_addSp(cell, ccp(sx, sy), "td_p_itemBkg1.png", {anchorCcp=ccp(0,1), scale=0.95})
        local shipVo=TDTowerSpVo:new(k, true)
        local shipCls=TDTowerSp:new(shipVo, bkgSp, self.layerNum, nil, {isAllInfo=true})
    end
end

function TDShowAllTowerDialog:dispose()
    G_rp("public/towerDefence/tdBag", 1)
    eventDispatcher:removeEventListener("Event_xxl_showAllSolider",self.updateFun)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end




