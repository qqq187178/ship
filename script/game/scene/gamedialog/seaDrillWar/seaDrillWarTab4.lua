seaDrillWarTab4 = commonDialog:new()

function seaDrillWarTab4:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc    
end

function seaDrillWarTab4:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function seaDrillWarTab4:initTableView()
    base:addNeedRefresh(self)
    self.bgLayer:removeAllChildrenWithCleanup(true)
    
    self.shopdata = seaDrillWarVoApi:getData("shopList")
    G_dayin(self.shopdata)
    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved        
    end
    self.tv = G_addTv(self.bgLayer,ccp(0,0),self.layerNum,CCSizeMake(640,G_SH-400),callfun,callfun2,170,math.ceil(SizeOfTable(seaDrillWarVoApi:getCfg("shopList"))/4),{anchorCcp=ccp(0,0),touchNum=12})

    G_addSp_noPlist(self.bgLayer,"public/seaDrillWar/seaDrillWar_shopBanner.png",ccp(320,G_SH-80),{anchorCcp=ccp(0.5,1),layerNum=self.layerNum,touchNum=13})
    G_addInfoBtn(self.bgLayer,self.layerNum,ccp(G_SW-50,G_SH-160),2,"seaDrillWar_tab4_info",{anchorCcp=ccp(0.5,0.5),paramTb={{},{seaDrillWarVoApi:getCfg("shopRefreshDays")}},touchNum=14})

    self.timeLb = G_addLb(self.bgLayer,ccp(240,G_SH-180),getlocal("serverSeaWarTeam_shop_time",{G_getCountdownTimeStr(seaDrillWarVoApi:getData("shopLastRefresh")+(30*86400)-base.serverTime)}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

    G_addWrapLb(self.bgLayer,ccp(250,G_SH-230),getlocal("seaDrillWar_shopDesc"),G_getLS(20,16),300,{anchorCcp=ccp(0,1)})

    G_addSp(self.bgLayer,ccp(550,G_SH-350),"cnd21_shop_numbg.png",{anchorCcp=ccp(0.5,0.5)})
    G_addItem(self.bgLayer,self.layerNum,ccp(480,G_SH-350),50,FormatItem(seaDrillWarVoApi:getCfg("shopProp"))[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true,touchNum=14})
    self.itenNumLb = G_addLb(self.bgLayer,ccp(550,G_SH-350),seaDrillWarVoApi:getData("p1"),20,{anchorCcp=ccp(0.5,0.5)})

    local function refreshEventListener1(event,data)
        if self:checkCanRefresh() == false then
            do return end
        end
        self.itenNumLb:setString(seaDrillWarVoApi:getData("p1"))
        self.tv:reloadData()
    end
    self.eventListener1 = refreshEventListener1
    eventDispatcher:addEventListener("seaDrillWar.task",refreshEventListener1)
end

function seaDrillWarTab4:tvHandler(cell,idx,cellH)
    for i=1,4,1 do
        local index = idx * 4 + i
        local itemCfg = seaDrillWarVoApi:getCfg("shopList")["i"..index]
        if itemCfg then
            G_addSp(cell,ccp(160*i-80,85),"seaDrillWar_itemBg.png",{anchorCcp=ccp(0.5,0.5)})
            local shopItem = FormatItem(itemCfg.r)[1]
            local costItem = FormatItem(seaDrillWarVoApi:getCfg("shopProp"))[1]
            G_addItem(cell,self.layerNum,ccp(160*i-80,110),80,shopItem,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
            if itemCfg.limit then
                G_addLb(cell,ccp(160*i-80,55),(itemCfg.limit-(self.shopdata["i"..index] or 0)).."/"..itemCfg.limit,20,{anchorCcp=ccp(0.5,0.5)})
            end
            local buyFunc = function()
                local function sureToBuy(selectNum)
                    local totalCost = itemCfg.cost * selectNum
                    -- 货币不足
                    if seaDrillWarVoApi:getData("p1")<totalCost then
                        G_showTipsDialog(getlocal("backstage30055"))
                        do return end
                    end

                    local function buyCallBack(fn,data)

                        local ret, sData = base:checkServerData(data)
                        if ret == true then
                            seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{shopItem.name}),30)
                            self.shopdata = seaDrillWarVoApi:getData("shopList")
                            local recordPoint = self.tv:getRecordPoint()
                            self.tv:reloadData()
                            self.tv:recoverToRecordPoint(recordPoint)
                            self.itenNumLb:setString(seaDrillWarVoApi:getData("p1"))
                            if sData.data.reward then
                                FormatItem2(sData.data.reward,true,true)
                            end
                            G_dadian2("seaDrillWar_shop"..index,1)
                        end
                        

                    end
                    socketHelper:seaDrillWar_shop(buyCallBack,"i"..index,selectNum)
                    -- acVipShop2VoApi:buy(index,selectNum,buyCallBack)
                end

                -- local costTb = {}
                -- costTb[costItem.type.."_"..costItem.key] = shopCfg.value
                -- smallDialog:showBuyPropsDialogWithSlider(self.layerNum+1,buyItem,costTb,sureToBuy,maxBuyNum)

                local params = {} -- newSmall的基础参数
                params.layerNum = self.layerNum + 1
                params.titleStr = " "
                params.width = 540
                params.height = 500
                params.jpgBg = true

                params.dataTb = {} -- newSmall的特殊处理参数
                params.dataTb.selectCallBack = sureToBuy
                params.dataTb.item = shopItem
                params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
                params.dataTb.selectMax = itemCfg.limit and math.min(itemCfg.limit - (self.shopdata["i"..index] or 0),math.floor(seaDrillWarVoApi:getData("p1") / itemCfg.cost)) or math.floor(seaDrillWarVoApi:getData("p1") / itemCfg.cost)
                params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
                params.dataTb.costItem = { pic = costItem.pic, num = itemCfg.cost, scale = 0.35}
                G_showSelectNumNewSD(params)
            end
            local buyBtn = G_addBtn(cell,self.layerNum,ccp(160*i-80,20),"","seaDrillWar_shopBtn.png","seaDrillWar_shopBtn.png",buyFunc,{anchorCcp=ccp(0.5,0.5)})
            G_addItem(cell,self.layerNum,ccp(160*i-120,20),50,FormatItem(seaDrillWarVoApi:getCfg("shopProp"))[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
            G_addLb(cell,ccp(160*i-60,20),itemCfg.cost,20,{anchorCcp=ccp(0.5,0.5)})
            if itemCfg.limit and itemCfg.limit - (self.shopdata["i"..index] or 0) == 0 then
                buyBtn:setEnabled(false)
            end
            if seaDrillWarVoApi:getData("p1") < itemCfg.cost then
                buyBtn:setEnabled(false)
            end
        end
    end
end

function seaDrillWarTab4:tick()
    if self.timeLb ~= nil then
        self.timeLb:setString(getlocal("serverSeaWarTeam_shop_time",{G_getCountdownTimeStr(seaDrillWarVoApi:getData("shopLastRefresh")+(30*86400)-base.serverTime)}))
    end
end

function seaDrillWarTab4:dispose()
    base:removeFromNeedRefresh(self)
    eventDispatcher:removeEventListener("seaDrillWar.task",self.eventListener1)
end