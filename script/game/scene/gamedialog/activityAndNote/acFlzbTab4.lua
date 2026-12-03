acFlzbTab4=commonDialog:new()

function acFlzbTab4:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acFlzbTab4:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acFlzbTab4:initTableView()
    local vo=acFlzbVoApi:getAcVo()
    self.tvLen=math.ceil(#vo.acCfg.discountShopList/3)
    self.tvW=G_SW
    self.tvH=260
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,20), self.layerNum+2, CCSizeMake(self.tvW, G_SH-380-50), callFun, callFun2, self.tvH, self.tvLen)
end

function acFlzbTab4:tvHandler(cell,idx,cellH)
    local function touch( ... )
    end
    local cellBg =LuaCCScale9Sprite:createWithSpriteFrameName("acFlzb_shopBg.png",CCRect(67, 49, 1, 2),touch)
    cellBg:setContentSize(CCSizeMake(self.tvW-30,cellH-2))
    cellBg:setAnchorPoint(ccp(0.5,1))
    cellBg:setPosition(ccp(self.tvW*0.5,cellH))
    cell:addChild(cellBg)

    local vo=acFlzbVoApi:getAcVo()
    local cfg=vo.acCfg.discountShopList[idx*3+1]
    G_addLb(cellBg, ccp((self.tvW-30)*0.5, cellH-18), getlocal("ac_flzb_lb7",{cfg.needLv}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), childNum=2})

    local tw=G_SW-20
    local posTb={tw*0.2,tw*0.5,tw*0.8}
    for i=1,3 do
      local ixs=idx*3+i-1
      local cellSp = LuaCCSprite:createWithSpriteFrameName("supplyShop_itemBg.png",function()end)
      cellSp:setAnchorPoint(ccp(0.5,0))
      -- cellSp:setOpacity(0)
      cellSp:setPosition(posTb[i],20)
      cell:addChild(cellSp)
      self:initCell(cellSp,ixs)
    end

    if cfg.needLv>vo.curLv then
        G_addScale9Sp(cell, ccp(self.tvW*0.5,cellH-35), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.tvW-30,cellH-32), {anchorCcp=ccp(0.5,1), childNum=10} )
        G_addSp(cell,ccp(self.tvW*0.5,cellH*0.5),"acFlzb_lock.png",{anchorCcp=ccp(0.5,0.5),childNum=11})
        G_addLb(cell,ccp(self.tvW*0.5,cellH*0.5-60),getlocal("backstage12013"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),childNum=11})
    end
end

function acFlzbTab4:initCell(cell,idx)
    local vo=acFlzbVoApi:getAcVo()
    local cfg=vo.acCfg.discountShopList[idx+1]
    local item=FormatItem(cfg.r, true, true)[1]
    local canBuyNum=cfg.limit-vo.ds[idx+1]
    local ix=1
    local curPrice=cfg.cost
    local itemNum=playerVoApi:getGems()
    local costBuyNum=math.floor(itemNum/curPrice)

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local function sureFun(buyNum)
                -- print(buyNum)
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.flzb then
                        acFlzbVoApi:updateData(sData.data.flzb) 
                        FormatItem2(sData.data.flzb.reward, true, true)
                        playerVoApi:setGems(playerVoApi:getGems()-buyNum*curPrice)
                        self:updateUI()
                        G_dadian2("flzb_tab4_"..(idx+1), buyNum)

                        if self.parent and self.parent.updatePro then
                            self.parent:updatePro()
                        end
                    end
                end
                socketHelper:flzb_dshop(idx+1, buyNum, realSwitchSubTab)
            end

            local params = {} -- newSmall的基础参数
            params.layerNum = self.layerNum + 1
            params.titleStr = " "
            params.width = 540
            params.height = 500
            params.jpgBg = true

            params.dataTb = {} -- newSmall的特殊处理参数
            params.dataTb.selectCallBack = sureFun
            params.dataTb.item = item
            params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
            params.dataTb.selectMax = math.min(canBuyNum,costBuyNum)
            params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
            params.dataTb.costItem = { pic = "IconGold.png", num = curPrice}
            G_showSelectNumNewSD(params)
            -- local td = acFlzbExDialog:new()
            -- local itemNum=playerVoApi:getGems()
            -- local costBuyNum=math.floor(itemNum/curPrice)
            -- local maxNum=math.min(canBuyNum,costBuyNum)
            -- td:init(self.layerNum+1,sureFun,1,maxNum,curPrice, true)
        end
    end

    local bkgW=G_getW(cell)
    local bkgH=G_getH(cell)
    local icon, iconScale = G_getItemIcon(item, 80, true, self.layerNum+2)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setPosition(bkgW*0.5,bkgH-30)
    cell:addChild(icon)

    local pic
    if cfg.discount>=0.6 then
        pic = "supplyShop_discount_1.png"
    elseif cfg.discount>=0.3 then
        pic = "supplyShop_discount_2.png"
    else
        pic = "supplyShop_discount_3.png"
    end
    local sellIcon = CCSprite:createWithSpriteFrameName(pic)
    sellIcon:setAnchorPoint(ccp(0.5,0.5))
    sellIcon:setPosition(10,bkgH-10)
    cell:addChild(sellIcon,10)

    local zheNum=(1-cfg.discount)*100

    local saleNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function( ... ) end)
    sellIcon:addChild(saleNumBg)
    saleNumBg:setOpacity(1)

    local midY = saleNumBg:getContentSize().height*0.5+10
    local scale=0.6
    G_addLb(sellIcon,ccp(10,midY),"-"..zheNum.."%",18,{anchorCcp=ccp(0,0.5)})
    -- local spPic="ac_zglb_red_"
    -- local sp=G_addSp(saleNumBg, ccp(0,midY), spPic.."10.png", {anchorCcp=ccp(0,0.5)})
    -- local sx=sp:getPositionX()+sp:getContentSize().width*scale
    -- sp:setScale(scale)

    -- local len = string.len(zheNum)
    -- for i=1,len do
    --     local picStr=spPic..string.sub(zheNum, i, i)..".png"
    --     local sp2=G_addSp(saleNumBg, ccp(sx,midY), picStr, {anchorCcp=ccp(0,0.5)})
    --     sp2:setScale(scale)
    --     sx = sp2:getPositionX()+sp2:getContentSize().width*scale
    -- end

    -- local sp=G_addSp(saleNumBg, ccp(sx,midY), spPic.."11.png", {anchorCcp=ccp(0,0.5)})
    -- sp:setScale(scale)
    -- sx = sp:getPositionX()+sp:getContentSize().width*scale
    -- saleNumBg:setContentSize(CCSizeMake(sx,sp:getContentSize().height*scale))
    -- saleNumBg:setAnchorPoint(ccp(0.5,0.5))
    -- saleNumBg:setPosition(sellIcon:getContentSize().width*0.5,sellIcon:getContentSize().height*0.5)
    -- saleNumBg:setRotation(-15)
    -- saleNumBg:setOpacity(0)

    local picNumsStr = GetTTFLabel("x"..item.num,18)
    picNumsStr:setAnchorPoint(ccp(1,0))
    picNumsStr:setPosition(ccp(icon:getPositionX()+40,icon:getPositionY()-80))
    cell:addChild(picNumsStr,2)

    local sy=160

    local btnItem1=GetButtonItem("supplyShop_btn_itemBuy.png","supplyShop_btn_itemBuy.png","supplyShop_btn_itemBuy.png",touch,idx+1)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    -- btnItem1:setScale(0.8)
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(ccp(bkgW*0.5,8))
    cell:addChild(btn1)

    local lastNumLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{canBuyNum,cfg.limit}),18)
    lastNumLb:setAnchorPoint(ccp(0.5,0.5))
    lastNumLb:setPosition(bkgW*0.5,sy-105)
    cell:addChild(lastNumLb)
    
    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setScale(1.2)
    goldIcon:setAnchorPoint(ccp(0,0.5))
    goldIcon:setPosition(icon:getPositionX()-50,sy-135)
    cell:addChild(goldIcon,1)

    local costStr2 = GetTTFLabel(curPrice,18)
    costStr2:setAnchorPoint(ccp(0,0.5))
    costStr2:setPosition(goldIcon:getPositionX()+45,goldIcon:getPositionY())
    cell:addChild(costStr2,1)
    -- costStr2:setColor(G_ColorGreen)

    if canBuyNum<1 or cfg.needLv>vo.curLv then
      btnItem1:setEnabled(false)
    end
end

function acFlzbTab4:updateUI()
    local vo = acFlzbVoApi:getAcVo()
    if vo and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        -- recordPoint.y=0
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acFlzbTab4:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end