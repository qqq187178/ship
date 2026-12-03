acNsxTab2=commonDialog:new()

function acNsxTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acNsxTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acNsxTab2:initTableView()
    local vo=acNsxVoApi:getAcVo()

    --刷新事件监听
    local function refreshListener(event,data)
        if acNsxTab2:checkCanRefresh() == true then
            self:updateUI()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("nsx.tab2.refresh",refreshListener)

    -- info  活动Banner 时间和弹出信息
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    if vo.appear == 1 then
        self.tab2Banner =CCSprite:create("public/acNsx/acNsxTiny/acNsx_banner.jpg")
    else
        self.tab2Banner =CCSprite:create("public/acNsx/acNsxC2/acNsx_c2_tab2_banner.jpg")
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.tab2Banner:setAnchorPoint(ccp(1,1))
    self.tab2Banner:setPosition(G_SW,G_SH-150)
    self.tab2Banner:setScale(G_SW/self.tab2Banner:getContentSize().width)
    self.bgLayer:addChild(self.tab2Banner)

    local timeLb1,timeLb2 =G_addAcTime(self.tab2Banner, vo.st, vo.acEt, ccp(G_getW(self.tab2Banner)/2, G_getH(self.tab2Banner) - 5), {anchorCcp=ccp(0.5,1), type=1, fsize=22, fColor=G_subTitleColor})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    local infoLable = "ac_nsx_info"
    if vo.appear >= 2 then
        infoLable = "ac_nsx_c"..vo.appear.."_info"
    end
    
    local infoParamTb = {{nil},{nil},{nil},{nil},{vo.acCfg.rankLimit}}
    local infonum = 7
    if base.harmonyversion==1 then
        infonum = 7
        infoLable = "sh_ac_nsx_c"..vo.appear.."_info"
        infoParamTb = {{nil},{"小道具箱"},{nil},{nil},{vo.acCfg.rankLimit}}
    end
    G_addInfoBtn(self.tab2Banner, self.layerNum+1, ccp(G_SW - 35, G_getH(self.tab2Banner)-30), infonum, infoLable,{touchNum=5, scale=1,paramTb=infoParamTb})

    --G_addSp(self.tab2Banner, ccp(G_getW(self.tab2Banner)-110, 30), "acNsx_icon_p3.png", {anchorCcp=ccp(1,0.5), scale=0.6})
    local shopItem = FormatItem(vo.acCfg.shopProp)[1]
    shopItem.num = vo.nsx_p3
    self.shopIcon = G_addItem(self.tab2Banner, self.layerNum+5, ccp(G_getW(self.tab2Banner)-110, 30), 60, shopItem, {anchorCcp=ccp(1,0.5), touchNum=2, isShowNum=false})
    G_addLb(self.tab2Banner, ccp(G_getW(self.tab2Banner)-90, 30), getlocal("alliance_email_content93",{vo.nsx_p3}), G_getLS(25,16), {anchorCcp=ccp(0,0.5),tag=208})

    --屏蔽层
    local topForbidBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    topForbidBg2:setTouchPriority(-(self.layerNum-1)*20-3)
    topForbidBg2:setContentSize(CCSizeMake(G_SW,G_getH(self.tab2Banner)+150))
    topForbidBg2:setVisible(false)
    topForbidBg2:setAnchorPoint(ccp(1,1))
    topForbidBg2:setPosition(G_SW,G_SH)--150
    self.bgLayer:addChild(topForbidBg2,6)

    --tv容器
    self.tvW=G_SW
    self.cellH=190
    self.tvLen=math.ceil(#vo.acCfg.shopList/4)
    self.tvH=30
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,self.tvH), self.layerNum, CCSizeMake(self.tvW, G_getH(self.bgLayer)-self.tvH-G_getH(self.tab2Banner)-160), callFun, callFun2, self.cellH, self.tvLen)


end

function acNsxTab2:tvHandler(cell,idx,cellH)
    local vo=acNsxVoApi:getAcVo()

    --创建商店物品
    local function G_addShopItem(cell,x,y,itemIdx,itemW)
        local playerShopPropNum
        if vo.nsx_p3~=nil then
            playerShopPropNum=vo.nsx_p3
        else
            playerShopPropNum=0
        end

        if vo.acCfg.shopList[itemIdx].limit==nil then
            vo.acCfg.shopList[itemIdx].limit = 9999999
        end

        local function buyBuyBuy()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.nsx then
                    acNsxVoApi:updateData(sData.data.nsx)
                    FormatItem2(sData.data.nsx.reward, true, true)
                    self:updateUI()
                    eventDispatcher:dispatchEvent("nsx.tab1.refresh")
                    if sData.data.tendertech then
                        require("luascript/script/game/gamemodel/tender/tenderTechVoApi")
                        tenderTechVoApi:formatData(sData.data.tendertech)
                    end
                end
            end

            local function sureBuy(buyNum)
                self.cost = buyNum * vo.acCfg.shopList[itemIdx].needShopPropNums
                socketHelper:nsx_shop(itemIdx, buyNum, realSwitchSubTab)
                G_dadian2("ac_nsx_shop_"..itemIdx,buyNum)
            end

            local td = acNsxBuyDialog:new()
            local canBuyNum=math.min((vo.acCfg.shopList[itemIdx].limit-vo.shop[itemIdx]),math.floor(playerShopPropNum/vo.acCfg.shopList[itemIdx].needShopPropNums))
            td:init(self.layerNum+2,sureBuy,1,canBuyNum,vo.acCfg.shopList[itemIdx].needShopPropNums)
        end

        local item = FormatItem(vo.acCfg.shopList[itemIdx].r)[1]
        local itemBkg=G_addSp(cell, ccp(x,y), "supplyShop_itemBg.png", {anchorCcp=ccp(0,1)})
        local nsxBtnEnable = true
        local shopItem=G_addItem(itemBkg, self.layerNum, ccp(G_getW(itemBkg)/2,65), itemW, item, {anchorCcp=ccp(0.5,0), touchNum=1, isShowNum=true})
        local numLbColor = G_attributeColor
        if vo.acCfg.shopList[itemIdx].limit <= vo.shop[itemIdx] then
            numLbColor = G_notOwnedColor
        end
        if vo.acCfg.shopList[itemIdx].limit ~= 9999999 then
            G_addLb(itemBkg, ccp(G_getW(itemBkg)/2, 35), getlocal("ac_qgjz_lb15",{vo.acCfg.shopList[itemIdx].limit-vo.shop[itemIdx],vo.acCfg.shopList[itemIdx].limit}), G_getLS(25,16), {anchorCcp=ccp(0.5,0),fColor=numLbColor})
        end
        local priceLbCollor = G_ownedColor
        local btnLb = ""
        if vo.acCfg.shopList[itemIdx].needShopPropNums > playerShopPropNum then
            priceLbCollor = G_notOwnedColor
        end
        if vo.acCfg.shopList[itemIdx].limit-vo.shop[itemIdx] > 0 then
            G_addLb(itemBkg, ccp(G_getW(itemBkg)/2-3, 15), getlocal("alliance_email_content93",{vo.acCfg.shopList[itemIdx].needShopPropNums}), G_getLS(25,16), {anchorCcp=ccp(0,0.5),fColor=priceLbCollor,childNum=9})
            -- G_addSp(itemBkg, ccp(G_getW(itemBkg)/2-20, 0), "acNsx_icon_p3.png", {anchorCcp=ccp(1,0), scale=0.4,childNum=9})

            local shopItem = FormatItem(vo.acCfg.shopProp)[1]
            G_addItem(itemBkg, self.layerNum+5, ccp(G_getW(itemBkg)/2-7, 15), 30, shopItem, {anchorCcp=ccp(1,0.5), isShowNum=false, childNum = 9, isNoBg=true, isShowTip = false})
        
        end
        if vo.acCfg.shopList[itemIdx].limit-vo.shop[itemIdx] < 1 then
            btnLb = getlocal("soldOut")
            nsxBtnEnable = false
        elseif playerShopPropNum < vo.acCfg.shopList[itemIdx].needShopPropNums then
            nsxBtnEnable = false
        end
        G_addBtn(itemBkg, self.layerNum, ccp(G_getW(itemBkg)/2,0), btnLb, "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyBuyBuy, {anchorCcp=ccp(0.5,0), touchNum=1, lbTag=itemIdx, enabled=nsxBtnEnable}) 
        if item.type=="p" then
            G_showPropDetail2(item.key,shopItem,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-2)--宝箱
        end


    end

    --存储商店物品排序的数组
    local cantbuylist={}
    local shoplist={}
    --
    for k,v in pairs(vo.acCfg.shopList) do
        if v.limit == nil then
            shoplist[#shoplist+1] = k
        elseif vo.shop[k] <  v.limit then
            shoplist[#shoplist+1] = k
        else
            cantbuylist[#cantbuylist+1] = k
        end
    end
    for k,v in pairs(cantbuylist) do
        shoplist[#shoplist+1] = v
    end

    --G_addShopItem(cell,x,y,itemIdx,itemW)self.tvW/2+148+10
    G_addShopItem(cell,10,cellH,shoplist[idx*4+1],80)
    if shoplist[idx*4+2]~=nil then
        G_addShopItem(cell,self.tvW/2-148-5,cellH,shoplist[idx*4+2],80)
    end
    if shoplist[idx*4+3]~=nil then
        G_addShopItem(cell,self.tvW/2+5,cellH,shoplist[idx*4+3],80)
    end
    if shoplist[idx*4+4]~=nil then
        G_addShopItem(cell,self.tvW-10-148,cellH,shoplist[idx*4+4],80)
    end



end 

function acNsxTab2:updateUI()
    local vo = acNsxVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          --在此刷新
          if acNsxTab2:checkCanRefresh() == true then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            local fixLb=tolua.cast(self.tab2Banner:getChildByTag(208),"CCLabelTTF")
            if (fixLb) then
                fixLb:setString(getlocal("alliance_email_content93",{vo.nsx_p3}))
            end
            local shopItem = FormatItem(vo.acCfg.shopProp)[1]
            shopItem.num = vo.nsx_p3
            if self.shopIcon ~= nil then
                self.shopIcon:removeFromParentAndCleanup(true)
                self.shopIcon = nil
                self.shopIcon = G_addItem(self.tab2Banner, self.layerNum+5, ccp(G_getW(self.tab2Banner)-110, 30), 60, shopItem, {anchorCcp=ccp(1,0.5), touchNum=2, isShowNum=false})
            end
          end
        end
    end
end

function acNsxTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    spriteController:removeTexture("public/acNsx/acNsxTiny/acNsx_banner.jpg")
    spriteController:removeTexture("public/acNsx/acNsxC2/acNsx_c2_tab2_banner.jpg")
    eventDispatcher:removeEventListener("nsx.tab2.refresh",self.refreshListener)
    self = nil
    
end

