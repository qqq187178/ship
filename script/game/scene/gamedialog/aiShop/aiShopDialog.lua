aiShopDialog=commonDialog:new()

function aiShopDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    spriteController:addPlist("public/aiShop/aiShopImages.plist")
    spriteController:addTexture("public/aiShop/aiShopImages.pvr.ccz")
    return nc
end


--用户处理特殊需求,没有可以不写此方法
function aiShopDialog:doUserHandler()
    self.panelLineBg:setVisible(false)
    local function callback( ... )
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    --背景
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgSp = LuaCCSprite:createWithFileName("public/aiShop/aiShop_bigBg.jpg",callback)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0.5, 0.5))
    bgSp:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    bgSp:setScale(math.max(G_VisibleSizeHeight/bgSp:getContentSize().height,G_VisibleSizeWidth/bgSp:getContentSize().width))
    self.bgLayer:addChild(bgSp)
    bgSp:setTouchPriority(-(self.layerNum-1)*20-1)
    
    self:initPages()
end

function aiShopDialog:initPages()
    local giftBg = CCSprite:create("public/aiShop/aiShop_giftBg.png")
    self:updateGift(giftBg,1)
    giftBg:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(giftBg,2)

    local bgSize = CCSizeMake(giftBg:getContentSize().width,giftBg:getContentSize().height)
    local giftBgY = G_VisibleSizeHeight*0.5 + bgSize.height * 0.5+40
    giftBg:setPosition(G_VisibleSizeWidth*0.5,giftBgY)

    
    local function close()
        
    end
    --以下代码处理上下遮挡层
    local topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),close)
    topforbidSp:setTouchPriority(-(self.layerNum-1)*20-5)

    local bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),close)
    bottomforbidSp:setTouchPriority(-(self.layerNum-1)*20-5)

    topforbidSp:setContentSize(CCSize(bgSize.width,bgSize.height-590))
    topforbidSp:setAnchorPoint(ccp(0.5,1))
    topforbidSp:setPosition(G_VisibleSizeWidth*0.5,giftBgY)
    self.bgLayer:addChild(topforbidSp,3)

    bottomforbidSp:setContentSize(CCSize(bgSize.width,90))
    bottomforbidSp:setAnchorPoint(ccp(0.5,0))
    bottomforbidSp:setPosition(G_VisibleSizeWidth*0.5,giftBgY - bgSize.height)
    self.bgLayer:addChild(bottomforbidSp,4)
    topforbidSp:setVisible(false)
    bottomforbidSp:setVisible(false)
    -- topforbidSp:setOpacity(100)
    -- bottomforbidSp:setOpacity(100)
    --以上代码处理上下遮挡层
end

function aiShopDialog:updateGift(bg,giftIndex)
    local giftBg = tolua.cast(bg:getChildByTag(2),"LuaCCSprite")
    if giftBg then
        giftBg:removeFromParentAndCleanup(true)
        giftBg = nil
    end
    local function callback( ... )
    end
    giftBg = LuaCCSprite:createWithFileName("public/aiShop/aiShop_giftBg.png",callback)
    giftBg:setAnchorPoint(ccp(0,0))
    giftBg:setPosition(ccp(0,0))
    bg:addChild(giftBg)
    giftBg:setTag(2)

    local gift = aiShopVoApi:getGiftReward(giftIndex)
    local tvSize = CCSizeMake(385,500)
    local tv
    local function checkTvScroll()
        if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local function tvCallBack(handler, fn, index, cel)
        if fn == "numberOfCellsInTableView" then
            if gift then
                return SizeOfTable(gift)
            end
            return 0
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(tvSize.width, 120)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            local barSp = LuaCCScale9Sprite:createWithSpriteFrameName("aiShop_bar.png",CCRect(10, 5, 2, 2),function()end)
            barSp:setContentSize(CCSizeMake(tvSize.width,barSp:getContentSize().height))
            barSp:setAnchorPoint(ccp(0,0))
            barSp:setPosition(0, 0)
            cell:addChild(barSp)

            local item = gift[index+1]
            -- print("~~~~~~~~~打印奖励: ")
            -- G_dayin(item)
            local rewardSp,scale=G_getItemIcon(item,100,true,self.layerNum+1,checkTvScroll)
            rewardSp:setAnchorPoint(ccp(0.5,0.5))
            rewardSp:setPosition(ccp(70, 65))
            cell:addChild(rewardSp)
            rewardSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)

            local nameLb = GetTTFLabelWrap(item.name,G_t5,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0, 1))
            nameLb:setPosition(rewardSp:getPositionX() + 60, rewardSp:getPositionY() + 40)
            cell:addChild(nameLb)

            local numLb = GetTTFLabel(tostring(FormatNumber(item.num)), G_t5)
            numLb:setAnchorPoint(ccp(0, 0))            
            numLb:setPosition(nameLb:getPositionX(), rewardSp:getPositionY() - 40)
            cell:addChild(numLb)

            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    tv = LuaCCTableView:createWithEventHandler(hd, tvSize, nil)
    tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    tv:setMaxDisToBottomOrTop(80)
    tv:setPosition(90, 90)
    giftBg:addChild(tv)
    giftBg:setTouchPriority(-(self.layerNum-1)*20-2)
    giftBg:setIsSallow(true)

    local function close()
        if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local closeBtnItem=GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
    closeBtnItem:setOpacity(0)
    local closeBtn=CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    closeBtn:setPosition(ccp(giftBg:getContentSize().width-41,giftBg:getContentSize().height-104))
    giftBg:addChild(closeBtn)

    
    local cost,costOld,sale = aiShopVoApi:getGiftCost(giftIndex)
    if costOld and cost then
        local saleLb=GetTTFLabel("SALE",22)
        saleLb:setAnchorPoint(ccp(0.5,0.5))
        saleLb:setPosition(ccp(giftBg:getContentSize().width-45,giftBg:getContentSize().height-268))
        giftBg:addChild(saleLb)

        local saleValueLb=GetTTFLabel(tostring(sale),30,true)
        saleValueLb:setAnchorPoint(ccp(0.5,0.5))
        saleValueLb:setPosition(ccp(giftBg:getContentSize().width-45,giftBg:getContentSize().height-222))
        giftBg:addChild(saleValueLb)

        local buyItem
        local function clickBuyGift(tag,object)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                -- print("~~~~~~~clickBuyGift: ", tag)
                if cost>playerVoApi:getGems() then
                    GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
                else
                    --购买奖励后，后端会返回新的奖励，直到奖励结束，直接关闭面板
                    local function successCallBack( ... )
                        gift = aiShopVoApi:getGiftReward(giftIndex)
                        if gift then
                            -- print("~~~~~~~~~~updateGift: ", giftIndex)
                            self:updateGift(bg,giftIndex)
                        else
                            self:close()
                        end
                    end
                    aiShopVoApi:buyGift(tag,successCallBack)
                end
            end
        end
        buyItem = GetButtonItem("aiShop_btn.png","aiShop_btnDown.png","aiShop_btnDown.png",clickBuyGift,giftIndex,"",G_t8)
        buyItem:setAnchorPoint(ccp(1,0))
        local buyMenu=CCMenu:createWithItem(buyItem)
        buyMenu:setPosition(ccp(giftBg:getContentSize().width,-70))
        buyMenu:setTouchPriority(-(self.layerNum-1)*20-7)
        giftBg:addChild(buyMenu)
        if aiShopVoApi:checkIfCanBuy(giftIndex) == false then
            buyItem:setEnabled(false)
        end

        -- 原价
        local listPriceY = 15
        local jiange = 5 -- 文字和数量和金币图标之间的间隔
        local goldSize = 50
        
        local listPriceGoldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
        local listPriceLb=GetTTFLabel(tostring(costOld),G_t5,true)
        local listPriceTitleLb = GetTTFLabel(getlocal("activity_xpzp_tab2_origin_price"), G_t5,true)
        local totalW = listPriceTitleLb:getContentSize().width+goldSize+listPriceLb:getContentSize().width+jiange*2
        
        listPriceTitleLb:setAnchorPoint(ccp(0,0.5))
        listPriceTitleLb:setPosition(ccp(buyMenu:getPositionX() - buyItem:getContentSize().width*0.5 - totalW * 0.5,listPriceY))
        giftBg:addChild(listPriceTitleLb)
        
        listPriceGoldIcon:setAnchorPoint(ccp(0,0.5))
        listPriceGoldIcon:setPosition(listPriceTitleLb:getPositionX()+listPriceTitleLb:getContentSize().width+jiange,listPriceY)
        giftBg:addChild(listPriceGoldIcon)
        listPriceGoldIcon:setScale(goldSize/listPriceGoldIcon:getContentSize().width)
        
        listPriceLb:setAnchorPoint(ccp(0,0.5))
        listPriceLb:setPosition(ccp(listPriceGoldIcon:getPositionX()  + goldSize + jiange,listPriceY))
        giftBg:addChild(listPriceLb)

        local line = CCSprite:createWithSpriteFrameName("redline.jpg")
        line:setScaleX((totalW+10)/line:getContentSize().width)
        -- line:setAnchorPoint(ccp(0,0.5))
        -- line:setPosition(ccp(listPriceTitleLb:getPositionX()-5,listPriceY))
        line:setAnchorPoint(ccp(0.5,0.5))
        line:setPosition(ccp(listPriceTitleLb:getPositionX() + totalW*0.5,listPriceY))
        line:setRotation(3)
        giftBg:addChild(line)

        -- 现价
        listPriceY = buyMenu:getPositionY() + buyItem:getContentSize().height * 0.5

        local priceGoldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
        priceGoldIcon:setScale(goldSize/priceGoldIcon:getContentSize().width)

        local priceLb=GetTTFLabel(tostring(cost),30,true)

        totalW = priceLb:getContentSize().width + goldSize + jiange

        priceGoldIcon:setAnchorPoint(ccp(0,0.5))
        priceGoldIcon:setPosition(buyMenu:getPositionX() - buyItem:getContentSize().width*0.5 - totalW * 0.5,listPriceY)
        giftBg:addChild(priceGoldIcon)

        priceLb:setAnchorPoint(ccp(0,0.5))
        priceLb:setPosition(ccp(priceGoldIcon:getPositionX() + goldSize + jiange,listPriceY))
        giftBg:addChild(priceLb)
    end
end

function aiShopDialog:dispose()
    spriteController:removePlist("public/aiShop/aiShopImages.plist")
    spriteController:removeTexture("public/aiShop/aiShopImages.pvr.ccz")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/aiShop/aiShop_bigBg.jpg")

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/aiShop/aiShop_giftBg.png")
end





