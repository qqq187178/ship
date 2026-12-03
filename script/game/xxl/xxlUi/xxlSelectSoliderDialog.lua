xxlSelectSoliderDialog=commonDialog:new()

function xxlSelectSoliderDialog:new(layerNum, stIxs)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    self.six1=stIxs or 1
    self.six2=1
    return nc
end

function xxlSelectSoliderDialog:showDialog(layerNum, stIxs)
    local openDialog=xxlSelectSoliderDialog:new(layerNum, stIxs)
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(G_SW,G_SH),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,nil,true,layerNum);
    sceneGame:addChild(vd,layerNum)
end

function xxlSelectSoliderDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    -- 上下共用参数
    self.itemW=120
    self.itemH=150
    self.tvW=G_SW
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end

    self.six1=self.stIxs
    local shipTb=xxlMag:ins():getShipTb()
    self.six2=shipTb[self.six1]

    XXL_getLb(self.bgLayer, ccp(G_SW*0.5,G_SH-40), getlocal("xxl_fight_lb4"), G_getLS(25,20), {anchorCcp=ccp(0.5,0.5)})
    -- top
    local topBkg=G_addSp_noPlist(self.bgLayer, "public/xxl/xxlBkg2.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1)})
    local titleBkg=XXL_getSp(topBkg, ccp(0,0), "xxl_p_img3.png", {anchorCcp=ccp(0,1)})
    XXL_getLb(titleBkg, XXL_getCenterP(titleBkg,0,5), getlocal("xxl_fight_lb8"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    local function callFun_top(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun_top(cell,idx,cellH)
        self:tvHandler_top(cell,idx,cellH)
    end
    self.tv_top = XXL_getTv(self.bgLayer, ccp(0,G_SH-360), nil, CCSizeMake(self.tvW, self.itemH), callFun_top, callFun2, self.itemH+10, 1)

    -- bottom
    G_addSp_noPlist(self.bgLayer, "public/allianceDomain/aD_contentBg.jpg", ccp(0,0), {anchorCcp=ccp(0,0)})

    self.tvH=G_SH-660
    local cellH=math.ceil(#sxrpgCfg.heroList/5)*self.itemH
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    self.tv = XXL_getTv(self.bgLayer, ccp(0,120), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, cellH, 1)

    local function sureHandler()
        self:close()
    end
    XXL_getBtn(self.bgLayer, self.layerNum, ccp(G_SW*0.5, 20), getlocal("confirm"), "ac_common_btn3.png", "ac_common_btn4.png", sureHandler, {anchorCcp=ccp(0.5,0)})
    return self.bgLayer
end

function xxlSelectSoliderDialog:tvHandler_top(cell,idx,cellH)
    local function setHandler(a,b,six)
        local shipTb=xxlMag:ins():getShipTb()
        if self.six1==six then
            shipTb[self.six1]=0

            xxlMag:ins():setShipTb(shipTb)
            local setStr=G_Json.encode(shipTb)
            G_setCache("xxl_fight_shipTb", setStr)
        end
        self.six1=six
        self.six2=shipTb[self.six1] or 1
        
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        local recordPoint=self.tv_top:getRecordPoint()
        self.tv_top:reloadData()
        self.tv_top:recoverToRecordPoint(recordPoint)
    end
    local shipTb=xxlMag:ins():getShipTb()
    for i=1,5 do
        local bkgSp=XXL_getSp(cell, ccp(25+(i-1)*self.itemW, 20), "xxl_p_itemBkg1.png", {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=2, tag=i, callFun=setHandler, scale=0.9})
        local shipId=shipTb[i]
        if shipId and shipId>0 then
            local shipVo=xxlShipVo:new(shipId)
            local shipSp=xxlShipSp:new(shipVo, bkgSp, self.layerNum)
        end
        if i==self.six1 then
            G_addScale9Sp(bkgSp, ccp(-12,-8), "xxl_p_select.png", CCRect(30, 30, 1, 1), CCSizeMake(self.itemW+28, self.itemH+18), {anchorCcp=ccp(0,0)})
        end
    end
end

function xxlSelectSoliderDialog:tvHandler(cell,idx,cellH)
    local lockShipIdxTb=xxlMag:ins():getTroops()
    local function setHandler(a,b,six)
        local shipTb=xxlMag:ins():getShipTb()
        for k,v in pairs(shipTb) do
            if v==lockShipIdxTb[six] then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("xxl_fight_lb30"),30)
                return
            end
        end
        self.six2=six
        shipTb[self.six1]=lockShipIdxTb[six]
        xxlMag:ins():setShipTb(shipTb)

        local setStr=G_Json.encode(shipTb)
        G_setCache("xxl_fight_shipTb", setStr)

        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        local recordPoint=self.tv_top:getRecordPoint()
        self.tv_top:reloadData()
        self.tv_top:recoverToRecordPoint(recordPoint)
    end
    for k,v in pairs(lockShipIdxTb) do
        local lNum=k%5==0 and 5 or k%5
        local sx=25+(lNum-1)*self.itemW
        local sy=cellH-(math.ceil(k/5)-1)*self.itemH-10
        local bkgSp=XXL_getSp(cell, ccp(sx, sy), "xxl_p_itemBkg1.png", {anchorCcp=ccp(0,1), layerNum=self.layerNum, touchNum=2, tag=k, callFun=setHandler, scale=0.9})
        local shipVo=xxlShipVo:new(v)
        local shipCls=xxlShipSp:new(shipVo, bkgSp, self.layerNum, true)

        if k==self.six2 then
            G_addScale9Sp(bkgSp, ccp(-12,-8), "xxl_p_select.png", CCRect(30, 30, 1, 1), CCSizeMake(self.itemW+28, self.itemH+18), {anchorCcp=ccp(0,0)})
        end
    end
end

function xxlSelectSoliderDialog:dispose()
    eventDispatcher:dispatchEvent("xxlDialogUpdate")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end




