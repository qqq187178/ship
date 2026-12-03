TDDialog=commonDialog:new()

function TDDialog:new(layerNum, chapterId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    self.chapterId=chapterId or 1
    return nc
end

function TDDialog:showDialog(layerNum, chapterId)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlPublic.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)


    local openDialog=TDDialog:new(layerNum, chapterId)
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(G_SW,G_SH),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,nil,true,layerNum);
    sceneGame:addChild(vd,layerNum)
end

function TDDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=function()end, touchNum=2, opacity=0} )

    -- 上下共用参数
    self.itemW=120
    self.itemH=150
    self.tvW=G_SW
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end

    self.six1=1
    local shipTb=TDSelectChapterVoApi:getSelTowerTb()
    self.six2=shipTb[self.six1]

    G_addLb(self.bgLayer, ccp(G_SW*0.5,G_SH-40), getlocal("td_title"), G_getLS(25,20), {anchorCcp=ccp(0.5,0.5)})
    -- top
    local topBkg=G_addSp_noPlist(self.bgLayer, "public/xxl/xxlBkg2.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1)})
    local titleBkg=G_addSp(topBkg, ccp(0,0), "xxl_p_img3.png", {anchorCcp=ccp(0,1)})
    G_addLb(titleBkg, G_getC(titleBkg,0,5), getlocal("xxl_fight_lb8"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    
    local function callFun_top(cell,idx,cellH)
        self:tvHandler_top(cell,idx,cellH)
    end
    self.tv_top = G_addTv(self.bgLayer, ccp(0,G_SH-360), nil, CCSizeMake(self.tvW, self.itemH), callFun_top, callFun2, self.itemH+10, 1)

    -- bottom
    G_addSp_noPlist(self.bgLayer, "public/allianceDomain/aD_contentBg.jpg", ccp(0,0), {anchorCcp=ccp(0,0)})

    self.tvH=G_SH-660
    local cellH=math.ceil(#towerDefenceCfg.casemateList/5)*self.itemH
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,120), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, cellH, 1)

    local function sureHandler()
        require "luascript/script/game/towerDefense/core/TDMapScene"
        TDMapScene:showDialog(self.layerNum, self.chapterId)
        self:close()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW*0.5, 20), getlocal("confirm"), "ac_common_btn3.png", "ac_common_btn4.png", sureHandler, {anchorCcp=ccp(0.5,0)})
    return self.bgLayer
end

function TDDialog:tvHandler_top(cell,idx,cellH)
    local towerTb=TDSelectChapterVoApi:getSelTowerTb()
    local function setHandler(a,b,six)
        if self.six1==six then
            towerTb[self.six1]=0

            local setStr=G_Json.encode(towerTb)
            G_setCache("td_fight_towerTb", setStr)
        end
        self.six1=six
        self.six2=towerTb[self.six1] or 1
        
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        local recordPoint=self.tv_top:getRecordPoint()
        self.tv_top:reloadData()
        self.tv_top:recoverToRecordPoint(recordPoint)
    end

    local chapterCfg=TDSelectChapterVoApi:getChaptInfoById(self.chapterId)
    for i=1,4 do
        local isFind=false
        for k,v in pairs(chapterCfg.cfg.cids) do
            if i==v then
                isFind=true
            end
        end

        local bkgSp=G_addSp(cell, ccp(25+(i-1)*self.itemW, 20), "xxl_p_itemBkg1.png", {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=20, tag=i, callFun=setHandler, scale=0.9})

        if isFind==false then
            G_addScale9Sp(cell, ccp(25+(i-1)*self.itemW, 20), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(bkgSp), G_getH(bkgSp)), {anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=function()end, touchNum=21, opacity=200} )
        end

        local towerId=towerTb[i]
        if towerId and towerId>0 then
            local shipVo=TDTowerSpVo:new(towerId)
            local shipSp=TDTowerSp:new(shipVo, bkgSp, self.layerNum)
        end
        if i==self.six1 then
            G_addScale9Sp(bkgSp, ccp(-12,-8), "xxl_p_select.png", CCRect(30, 30, 1, 1), CCSizeMake(self.itemW+28, self.itemH+18), {anchorCcp=ccp(0,0)})
        end
    end
end

function TDDialog:tvHandler(cell,idx,cellH)
    local selTowerTb=TDSelectChapterVoApi:getHasTowerTb()
    local function setHandler(a,b,six)
        local towerTb=TDSelectChapterVoApi:getSelTowerTb()
        for k,v in pairs(towerTb) do
            if v==selTowerTb[six] then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("xxl_fight_lb30"),30)
                return
            end
        end
        self.six2=six
        towerTb[self.six1]=selTowerTb[six]

        local setStr=G_Json.encode(towerTb)
        G_setCache("td_fight_towerTb", setStr)

        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        local recordPoint=self.tv_top:getRecordPoint()
        self.tv_top:reloadData()
        self.tv_top:recoverToRecordPoint(recordPoint)
    end
    for k,v in pairs(selTowerTb) do
        local lNum=k%5==0 and 5 or k%5
        local sx=25+(lNum-1)*self.itemW
        local sy=cellH-(math.ceil(k/5)-1)*self.itemH-10
        local bkgSp=G_addSp(cell, ccp(sx, sy), "xxl_p_itemBkg1.png", {anchorCcp=ccp(0,1), layerNum=self.layerNum, touchNum=2, tag=k, callFun=setHandler, scale=0.9})
        local shipVo=TDTowerSpVo:new(v)
        local shipCls=TDTowerSp:new(shipVo, bkgSp, self.layerNum, true)

        if k==self.six2 then
            G_addScale9Sp(bkgSp, ccp(-12,-8), "xxl_p_select.png", CCRect(30, 30, 1, 1), CCSizeMake(self.itemW+28, self.itemH+18), {anchorCcp=ccp(0,0)})
        end
    end
end

function TDDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end




