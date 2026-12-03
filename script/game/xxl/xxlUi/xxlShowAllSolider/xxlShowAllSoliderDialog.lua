xxlShowAllSoliderDialog=commonDialog:new()

function xxlShowAllSoliderDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    return nc
end

function xxlShowAllSoliderDialog:showDialog(layerNum)
    local openDialog=xxlShowAllSoliderDialog:new()
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(G_SW,G_SH),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,nil,true,layerNum);
    sceneGame:addChild(vd,layerNum)
end

function xxlShowAllSoliderDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    XXL_getLb(self.bgLayer, ccp(G_SW*0.5,G_SH-40), getlocal("xxl_fight_lb3"), G_getLS(25,20), {anchorCcp=ccp(0.5,0.5)})

    local function updateFun()
        if self.tv then
            self.tv:reloadData()
        end
    end
    self.updateFun=updateFun
    eventDispatcher:addEventListener("Event_xxl_showAllSolider",self.updateFun)
    -- G_addSp_noPlist(self.bgLayer, "public/allianceDomain/aD_contentBg.jpg", ccp(0,0), {anchorCcp=ccp(0,0)})

    self.itemW=120
    self.itemH=150
    self.tvW=G_SW
    self.tvH=G_SH-20-90
    local cellH=math.ceil(#sxrpgCfg.heroList/5)*(self.itemH)
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = XXL_getTv(self.bgLayer, ccp(0,20), self.layerNum+1, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, cellH, 1)

    return self.bgLayer
end

function xxlShowAllSoliderDialog:tvHandler(cell,idx,cellH)
    for k,v in pairs(sxrpgCfg.heroList) do
        local lNum=k%5==0 and 5 or k%5
        local sx=25+(lNum-1)*self.itemW
        local sy=cellH-(math.ceil(k/5)-1)*self.itemH
        local bkgSp=XXL_getSp(cell, ccp(sx, sy), "xxl_p_itemBkg1.png", {anchorCcp=ccp(0,1), scale=0.95})
        local shipVo=xxlShipVo:new(k, true)
        local shipCls=xxlShipSp:new(shipVo, bkgSp, self.layerNum, nil, {isAllInfo=true})
    end
end

function xxlShowAllSoliderDialog:dispose()
    eventDispatcher:removeEventListener("Event_xxl_showAllSolider",self.updateFun)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end




