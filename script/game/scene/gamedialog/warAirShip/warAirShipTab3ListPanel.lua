-- 战争飞艇第三个页签（武装）里的武器图鉴面板
warAirShipTab3ListPanel = newSmallDialog:new()
function warAirShipTab3ListPanel:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function warAirShipTab3ListPanel:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end

function warAirShipTab3ListPanel:initContent()
    self:initTableView()
end

--设置对话框里的tableView
function warAirShipTab3ListPanel:initTableView(tag)
    self.tvData,self.newTb=self:getTvData()
    self.tabTb={}
    self.newSpTb={}
    self.six=1
    local function tabClkFun(a,b,tag)
        self.six=tag
        for i=1,4 do
            self.tabTb[i]:initWithSpriteFrameName("warAirShip_hc_tab2.png")
        end
        self.tabTb[tag]:initWithSpriteFrameName("warAirShip_hc_tab1.png")
        if self.tv then
            self.tv:reloadData()
        end

        self:removeNew()
    end
    
    local tx=10
    local ty=self.conH
    for i=1,4 do
        local mx=tx+63.5+(i-1)*130
        local my=ty-23.5
        local pic=i==1 and "warAirShip_hc_tab1.png" or "warAirShip_hc_tab2.png"
        self.tabTb[i]=G_addSp(self.contentBg, ccp(mx, my), pic, {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=7, callFun=tabClkFun, tag=i})

        G_addLb(self.tabTb[i], G_getC(self.tabTb[i]), getlocal("tacLottery_quality"..i), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=G_AccessoryColorTb[i]})

        if #self.newTb[i]>0 and i>1 then
            self.newSpTb[i]=G_addSp(self.contentBg, ccp(mx-63.5-8, my+23.5+8), "warAirShip_hc_new.png", {anchorCcp=ccp(0,1)})
        end
    end

    local bkgSp=G_addScale9Sp(self.contentBg, ccp(self.conW*0.5, ty-47-5), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(self.conW-20,self.conH-47-5-80), {anchorCcp=ccp(0.5,1)} )

    local function sureFun()
        self:close()
    end
    G_addBtn(self.contentBg, self.layerNum, ccp(self.conW*0.5,10), getlocal("confirm"), "newUI_btn1.png","newUI_btn1.png", sureFun, {anchorCcp=ccp(0.5,0)})

    local tvY = 90
    self.tvW= G_getW(bkgSp)
    self.tvH = G_getH(bkgSp)-10
    self.tvLen=math.ceil(#self.tvData[self.six]/5)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.tvW, self.tvH), nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 5))
    self.tv:setPosition(5, tvY)
    self.contentBg:addChild(self.tv,5)
    self.tv:setMaxDisToBottomOrTop(50)

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.contentBg, ccp(G_getW(self.contentBg)/2, tvY + self.tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.contentBg, ccp(G_getW(self.contentBg)/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})

    self:removeNew()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function warAirShipTab3ListPanel:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        self.tvLen=math.ceil(#self.tvData[self.six]/5)
        return self.tvLen
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.tvW, 100)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local function showInfo(a,b,tag)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                warAirShipVoApi:showHXLvInfo(self.layerNum, "s"..tag, nil, nil, "sure")
            end
        end

        local cfgTb=self.tvData[self.six]

        for i=1,5 do
            local sidx=i+5*idx
            local cfg=cfgTb[sidx]
            if cfg then
                local sx=25+40+(i-1)*100
                local bkgSp=G_addSp(cell, ccp(sx,5), G_iconBkg_new_tb[cfg.quality], {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, touchNum=4, callFun=showInfo, scale=0.9, tag=tonumber(RemoveFirstChar(cfg.sid))})
                local iconSp=G_addSp(bkgSp, G_getC(bkgSp), warAirShipStrengApi:getHxIconPic(cfg.sid), {anchorCcp=ccp(0.5,0.5)})

                local isHas=false
                local allTb=warAirShipVoApi:getWeaponsTb()
                for k,v in pairs(allTb) do
                    if v.sid==cfg.sid then
                        isHas=true
                    end
                    print("dsljflsdjfsl", isHas, v.sid, cfg.sid)
                end
                if isHas==false then
                    G_addScale9Sp(bkgSp, ccp(0,0), "BlackAlphaBg.png", CCRect(9,9,2,2), CCSizeMake(G_getW(bkgSp), G_getH(bkgSp)), {anchorCcp=ccp(0,0), childNum=5} )
                end

                for k,v in pairs(self.newTb[self.six]) do
                    if v==cfg.sid then
                        G_addSp(bkgSp, ccp(-8, 95+8), "warAirShip_hc_new.png", {anchorCcp=ccp(0,1), childNum=7})
                    end
                end
            end
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function warAirShipTab3ListPanel:getTvData()
    local cfg=airshipCfg.skill
    local tb={{},{},{},{}}
    local newTb={{},{},{},{}}
    for k,v in pairs(cfg) do
        if v.isShowBook then
            table.insert(tb[v.quality-1], v)
            if v.isNew and v.isNew==1 then
                local isNew=G_getCache("warAirShip_tab3_list_new_7"..v.sid)
                if isNew and isNew=="true" then
                else
                    table.insert(newTb[v.quality-1], v.sid)
                end
            end
        end
    end
    local function sortFun(a,b)
        if a and b and a.skillType>b.skillType then
            return true
        end
    end
    for k2,v2 in pairs(tb) do
        table.sort(v2, sortFun)
    end
    return tb,newTb
end

function warAirShipTab3ListPanel:removeNew()
    if self.newSpTb[self.six] then
        self.newSpTb[self.six]:setVisible(false)
    end

    if self.newTb[self.six] then
        for k,v in pairs(self.newTb[self.six]) do
            G_setCache("warAirShip_tab3_list_new_7"..v, "true")
        end
        self.newTb[self.six]={}
    end
end

