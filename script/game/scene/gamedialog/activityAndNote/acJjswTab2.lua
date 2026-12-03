acJjswTab2={}

function acJjswTab2:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    nc.proItem = {}

    G_ap("public/acDouble112022/acDouble112022Img")
    G_ap("public/supplyShop/supplyShopImages")
	return nc
end	

function acJjswTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acJjswTab2:initView()
    G_addSp(self.bgLayer, ccp(G_SW*0.5,G_SH-80), "ac_jjsw_banner3.png", {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=3, callFun=function()end})

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_SH - 245)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local vo = acJjswVoApi:getAcVo()
    local item = FormatItem(vo.acCfg.prop,nil,true)[1]
    local topBkg = G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-210), "ac_jjsw_banner2.png", {anchorCcp=ccp(0.5,1)})
    G_addWrapLb(topBkg, ccp(250, G_getH(topBkg)*0.5), getlocal("ac_jjsw_desc2"), 20, 300, {anchorCcp=ccp(0, 0.5),lbType="left"})
    item.num = vo.a1
    local icon = G_addItem(topBkg,self.layerNum,ccp(50, G_getH(topBkg)*0.5),80,item,{isHideHasNum=true, isShowNum = true,anchorCcp = ccp(0, 0.5), numTag=111, touchNum=4})
    self.itemLb = tolua.cast(icon:getChildByTag(111),"CCLabelTTF")
end

function acJjswTab2:updateUI()
    local vo = acJjswVoApi:getAcVo()
    self.itemLb:setString("x"..vo.a1)
    if self and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acJjswTab2:initTableView()
    local vo = acJjswVoApi:getAcVo()
    local cfg = acJjswVoApi:getAcCfg()

    self.shopCfg = cfg.store

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH - 360),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv)
end


function acJjswTab2:eventHandler(handler,fn,idx,cel)
    local width = G_SW
    local cellH = 182
    if fn=="numberOfCellsInTableView" then
        return math.ceil(#self.shopCfg/3)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(width,cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local vo = acJjswVoApi:getAcVo()
        local cellNode
        local itemW1 = 148
        local midW1 = 46
        local sx = 50 + itemW1*0.5
        for i=1,3 do
            local shopCfg = self.shopCfg[idx*3 + i]
            local buyNum = vo.shop["i"..(idx*3 + i)] or 0
            if shopCfg==nil then
                return cell
            end
            local itemBg = G_addSp(cell, ccp(sx+(i-1)*(itemW1+midW1), cellH), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5, 1)})
            local bW,bH = G_getW(itemBg),G_getH(itemBg)
            --奖励
            local rd = FormatItem(shopCfg.r, nil, true)[1]
            local icon = G_addItem(itemBg,self.layerNum,ccp(bW / 2, bH - 35),80,rd,{isShowNum = true,anchorCcp = ccp(0.5,1)})

            if rd.type == "p" then
                G_showPropDetail2(rd.key,icon,nil,nil,self.layerNum,88,0)
            end

            --购买按钮
            local function buyFunc(idx)
                if shopCfg.lim - buyNum<1 then
                    return
                end
                if vo.a1<1 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jjsw_item_not_enough"),28)
                    return
                end
                self:buyItem(idx)
            end
            local buyItem, buyMenu = G_addBtn(itemBg, self.layerNum, ccp(bW / 2, 0), "", "ac_double112022_shopBtn.png", "ac_double112022_shopBtn.png", buyFunc, {tag = shopCfg.index,touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1})
            local btnH = G_getH(buyItem)
            if shopCfg.lim - buyNum<1 then
                G_addLb(buyItem, ccp(bW*0.5, btnH*0.5),getlocal("ac_yjqx_box_shop_tips"), G_getLS(18,16), {anchorCcp=ccp(0.5, 0.5), childNum=1})
            else
                G_addSp(buyItem, ccp(35, btnH*0.5), "IconGold.png", {anchorCcp=ccp(0.5, 0.5)})
                G_addLb(buyItem, ccp(bW*0.5 + 15, btnH*0.5+9),shopCfg.sell, G_getLS(18,16), {anchorCcp=ccp(0.5, 0.5), childNum=1})
                G_addLb(buyItem, ccp(bW*0.5 + 15, btnH*0.5-9),shopCfg.dim, G_getLS(18,16), {anchorCcp=ccp(0.5, 0.5), childNum=1})
                local lineSp = G_addSp(buyItem, ccp(bW*0.5 + 15, btnH*0.5-9), "redline.jpg", {anchorCcp=ccp(0.5,0.5), scaleX=55/4, scaleY=2/4, childNum=3})
                lineSp:setRotation(15)
                lineSp:setOpacity(180)
            end

            if shopCfg.lim then
                local limStr = (shopCfg.lim - buyNum) .. "/" .. shopCfg.lim
                G_addLb(itemBg, ccp(bW / 2, 155),limStr , 18, {anchorCcp=ccp(0.5, 0.5), childNum=2})
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acJjswTab2:buyItem(idx)
    local vo = acJjswVoApi:getAcVo()
    local cfg = vo.acCfg.store[idx]
    local buyNum = vo.shop["i"..idx] or 0
    local rd = FormatItem(cfg.r, nil, true)[1]
    local maxNum = 0
    local canNum = math.floor(playerVoApi:getGems() / cfg.sell)

    if cfg.lim and cfg.lim - buyNum <= 0 then
        -- 道具不足
        G_showTipsDialog(getlocal("noenough_prop1"))
        return
    elseif playerVoApi:getGems() < cfg.sell then
        -- 钻石不足
        local function gotoChargeFun()
            if closeFun then
                closeFun()
            end
            G_goToDialog("gb",self.layerNum,true)
        end
        smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{cfg.sell-playerVoApi:getGems()}), nil, self.layerNum + 1)
        return
    end

    if cfg.lim then
        maxNum = cfg.lim - buyNum
    else
        maxNum = canNum
    end
    maxNum = math.min(vo.a1, maxNum)
    maxNum = maxNum > canNum and canNum or maxNum

    local function confirmFunc(selectNum)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jjsw then
                acJjswVoApi:updateData(sData.data.jjsw)
                FormatItem2(sData.data.reward, true, true)
                self:updateUI()
                playerVoApi:setGems(playerVoApi:getGems()-selectNum*cfg.sell)
                G_dadian2("acjjsw_shop_"..cfg.index, selectNum)
            end
        end
        socketHelper:jjsw_buy(cfg.index, selectNum, realSwitchSubTab)
    end
    local params = {}
    params.layerNum = self.layerNum + 1
    params.titleStr = " "
    params.width = 540
    params.height = 500
    params.jpgBg = true

    params.dataTb = {} -- newSmall的特殊处理参数
    params.dataTb.selectCallBack = confirmFunc
    params.dataTb.item = rd
    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
    params.dataTb.selectMax = maxNum
    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
    params.dataTb.costItem = { pic = "IconGold.png", num = cfg.sell}
    params.dataTb.costItem2 = { pic = "ac_jjsw_item_icon.png", num = 1, scale=0.4}
    G_showSelectNumNewSD(params)
end

function acJjswTab2:dispose()
    self.proItem = {}
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    G_rp("public/acDouble112022/acDouble112022Img")
    G_rp("public/supplyShop/supplyShopImages")
end
