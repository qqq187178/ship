-- 万人团购tab1 购买道具界面
acWrtgTab1=commonDialog:new()

function acWrtgTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acWrtgTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.selectItemIndex = 1
    self.refreshNum=0 -- 一分钟刷一次

    self:initTableView()
    return self.bgLayer
end

function acWrtgTab1:initTableView()
    local vo=acWrtgVoApi:getAcVo()
    local acAppear = 1
    if vo and vo.version then
        acAppear = vo.version
    end

    local reward = FormatItem(vo.acCfg.pool, nil, true)
    
    if self.parent and self.parent.contentPosY then
        self.tvH = self.parent.contentPosY - 5
    end

    -- 背景图
    local contentBgY = self.parent.contentPosY + 95
    local bkgstr = "public/acWrtg/ac_wrtg_content_Bkg.jpg"
    local hisbtnstr = "ac_common_log2.png"
    if acAppear > 1 then
        bkgstr = "public/acWrtg/ac_wrtg_content_Bkg_v"..acAppear..".jpg"
        hisbtnstr = "ac_wrtg_logbtn_v"..acAppear..".png"
        if acAppear == 3 then
            contentBgY = self.parent.contentPosY - 5
            hisbtnstr = "ac_wrtg_logbtn_v2.png"
        end
    end
    local contentBkg = G_addSp_noPlist(self.bgLayer, bkgstr, ccp(G_SW * 0.5, contentBgY), {anchorCcp=ccp(0.5, 1), childNum = 1})
    -- log按钮
    local function showLog()
        self:showLogDialog()
    end
    local historyBtn, historyMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(G_getW(self.bgLayer) - 10, self.parent.contentPosY + 10), "", hisbtnstr, hisbtnstr, showLog, {anchorCcp=ccp(1, 1)})
    if acAppear == 3 then
        historyMenu:setPositionY(self.parent.contentPosY - 10)
    end
    -- tableview
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,5), nil, CCSizeMake(G_SW, self.tvH), callFun, callFun2, self.tvH, 1, {childNum = 2})

    -- 页面底下的一行描述
    G_addWrapLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2, 5), getlocal("ac_wrtg_lb4"), G_getLS(20,16), G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 0), lbType="center", childNum = 3})
    
end

function acWrtgTab1:tvHandler(cell,idx,cellH)
    local vo=acWrtgVoApi:getAcVo()
    local acAppear = 1
    if vo and vo.version then
        acAppear = vo.version
    end
    -- 中间的道具购买次数信息面板
    local contentBkgSize = CCSizeMake(G_SW - 40, 615)
    if acAppear == 3 then
        contentBkgSize = CCSizeMake(G_SW - 40, 580)
    end
    local contentBkg = G_addScale9Sp(cell, ccp(G_SW/2 - 5, cellH), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), contentBkgSize, {anchorCcp=ccp(0.5, 1)} )
    contentBkg:setOpacity(0)
    local centerX = contentBkgSize.width/2 + 5

    local itemSize = 190

    local curGetGemNum = vo.r or 0
    local rewardSelcet = vo.acCfg.shopList[self.selectItemIndex]
    local itemSelcet = FormatItem(rewardSelcet.r)[1]
    local discount = acWrtgVoApi:getPriceIndex(self.selectItemIndex) -- 当前是第几当价位
    local curPrcie = rewardSelcet.price[discount] -- 当前价格
    local zheNum = rewardSelcet.discount[discount] -- 当前折扣
    local canGetGemNum = acWrtgVoApi:getReturnGemNum() - curGetGemNum -- 当前可返还钻石数量
    local curTotalBuyNum = vo.cinfo[self.selectItemIndex] or 0
    -- 剩余可购买次数
    local personalBuyNum = acWrtgVoApi:getTotalBuyNum(self.selectItemIndex) -- 自己的购买次数
    local personalBuyNumLeft = rewardSelcet.limit - personalBuyNum -- 剩余购买次数

    -- 中间道具大图标
    local bigItemIcon = G_addItem(contentBkg, self.layerNum, ccp(centerX, contentBkgSize.height - 220), 110, itemSelcet, {anchorCcp=ccp(0.5, 0.5), touchNum=5, isShowNum=true})
    
    -- 打折数字
    if zheNum < 1 then
        self:setZheNum(bigItemIcon, zheNum * 100)
    end


    local fontSize = G_getLS(20,16)
    -- 道具名字
    local nameLb = G_addLb(contentBkg, ccp(centerX, contentBkgSize.height - 280), itemSelcet.name, G_getLS(16,14), {anchorCcp=ccp(0.5, 1), fColor=ccc3(112,75,54)})
    if acAppear == 2 then
        nameLb:setColor(ccc3(187, 187, 187))
    elseif acAppear == 3 then
        nameLb:setColor(G_ColorWhite)
    end
    -- 进度条
    local maxBuyNum = rewardSelcet.counts[#rewardSelcet.counts] -- 最大购买次数
    local curBuyNum = math.min(curTotalBuyNum, maxBuyNum) -- 当前购买总次数
    local stageNum = #rewardSelcet.counts
    local function gerNexNum(i)
        if i<1 then
            return 0
        end
        return rewardSelcet.counts[i]
    end

    local function getPer()
        local pW = 100/(stageNum -1)
        local per = 0
        for i=2, stageNum do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if curBuyNum>=curNum then
                per=per+pW
            else
                per=per+(curBuyNum-preNum)/(curNum-preNum)*pW
                return per
            end
        end
        return per
    end
    local per = getPer()
    local scaleX = 0.9
    -- 进度条
    local proY = contentBkgSize.height/2 - 40
    if acAppear == 2 then
        proY = proY + 15
    end
    local proX = centerX - 8
    local propbkgstr = "ac_wrtg_proBg.png"
    local propstr = "ac_wrtg_pro.png"
    if acAppear > 1 then
        propbkgstr =  "ac_wrtg_proBg_v"..acAppear..".png"
        propstr =  "ac_wrtg_pro_v"..acAppear..".png"
    end
    local loadingBg = CCSprite:createWithSpriteFrameName(propbkgstr);
    loadingBg:setAnchorPoint(ccp(0.5, 0.5));
    loadingBg:setPosition(proX, proY);
    contentBkg:addChild(loadingBg,1);
    loadingBg:setScaleX(scaleX)

    local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName(propstr));
    loadingProgress:setType(kCCProgressTimerTypeBar);
    loadingProgress:setMidpoint(ccp(0,0));
    loadingProgress:setBarChangeRate(ccp(1,0));
    loadingProgress:setAnchorPoint(ccp(0.5, 0.5));
    loadingProgress:setPercentage(per);
    loadingProgress:setPosition(proX, proY);
    contentBkg:addChild(loadingProgress,2)
    loadingProgress:setScaleX(scaleX)

    -- 全服已经购买次数
    local allseverlb = G_addWrapLb(contentBkg, ccp(centerX, loadingBg:getPositionY() + G_getH(loadingBg)/2 + 5), getlocal("ac_wrtg_lb3", {curTotalBuyNum}), fontSize, contentBkgSize.width - itemSize - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})
    if acAppear == 2 then
        allseverlb:setColor(ccc3(183, 247, 255))
        allseverlb:setFontSize(G_getLS(20, 16))
        --allseverlb:setPositionY(allseverlb:getPositionY()+ 10)
    elseif acAppear == 3 then
        allseverlb:setColor(ccc3(183, 247, 255))
        allseverlb:setFontSize(G_getLS(20, 16))
        allseverlb:setPositionY(loadingBg:getPositionY() + G_getH(loadingBg)/2)
    end

    local beginX = loadingBg:getPositionX() - (G_getW(loadingBg)/2 * scaleX)

    local proW=loadingBg:getContentSize().width * scaleX
    for i=1, (stageNum - 1) do

        -- 人数lb
        local needNum = rewardSelcet.counts[i + 1]
        local bx=beginX+proW/(stageNum - 1)*(i)
        local fColor = G_ColorWhite
        -- if needNum > curBuyNum then
        --     fColor = G_ColorRed
        -- end
        local needNumLb = G_addWrapLb(contentBkg, ccp(bx, proY - 20), needNum, G_getLS(14, 12), 70, {fColor=fColor, anchorCcp=ccp(0.5, 0.5), lbType="center",childNum=6})

        local pSp = ((needNum > curBuyNum) and "acHhjj_proPoint2.png" or "acHhjj_proPoint1.png")
        local zheNumLbScale = 0.5
        if acAppear > 1 then
            pSp = "ac_wrtg_proPoint_v"..acAppear..".png"
            if acAppear == 3 then
                zheNumLbScale =1
            end
        end
        G_addSp(contentBkg, ccp(bx, proY), pSp, {anchorCcp=ccp(0.5,0.5), childNum=3})

        -- 打折的标签
        local numBg = G_addScale9Sp(contentBkg, ccp(bx, needNumLb:getPositionY() - G_getH(needNumLb)/2 - 5), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(40, 25), {anchorCcp=ccp(0.5, 0.5), opacity=0})
        acWrtgVoApi:addNumSp(numBg, (tonumber(rewardSelcet.discount[i + 1]))*100, true, zheNumLbScale)
    end

    local btnY = 162
    -- 购买按钮

    local function buyFun()

        local function gotoChargeFun()
            if closeFun then
                closeFun()
            end
            G_goToDialog("gb",self.layerNum,true)
        end
        local function secondConfirm(buyNum)
            local function buyCallBaack()
                self:updateUI()
                playerVoApi:setGems(playerVoApi:getGems()-buyNum * curPrcie)
            end
            acWrtgVoApi:buyItem(self.selectItemIndex, buyNum, buyCallBaack)
        end

        if playerVoApi:getGems()<curPrcie then -- 钻石不够
            smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{curPrcie}), nil, self.layerNum + 1)
        elseif personalBuyNumLeft <= 0 then -- 购买数不足
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qgjz_lb30"),30)
        elseif acWrtgVoApi:checkCanGetGem() == true then -- 到了活动最后一天不能买了
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wrtg_lb5"), G_getLS(28, 26))
        else
            -- 可以购买的道具数量
            local canBuyNum = math.min(math.floor(playerVoApi:getGems()/curPrcie), personalBuyNumLeft)
            local costTb = {}
            costTb["gem"] = curPrcie
            -- 批量购买的弹板
            smallDialog:showBuyPropsDialogWithSlider(self.layerNum+1,itemSelcet,costTb,secondConfirm,canBuyNum)
        end

    end
    local btnsp1 = "ac_wrtg_btnBuy.png"
    local btnsp2 = "ac_wrtg_btnBuy_down.png"
    if acAppear > 1 then
        btnsp1 = "ac_wrtg_btnBuy_v"..acAppear..".png"
        btnsp2 = "ac_wrtg_btnBuy_down_v"..acAppear..".png"
    end
    local btnBuy = G_addBtn(contentBkg, self.layerNum, ccp(centerX, btnY), "", btnsp1, btnsp2, buyFun, {anchorCcp=ccp(0.5, 0.5), touchNum=5, lbTag = 100})
    -- 当前价格
    local priceLb = G_addLb(contentBkg, ccp(centerX, btnY), curPrcie, G_getLS(18,16), {anchorCcp=ccp(0, 0.5), fColor=ccc3(0,0,0)})
    if playerVoApi:getGems()<curPrcie then -- 钻石数量不够买一个的
        priceLb:setColor(G_ColorRed)
    end
    -- 钻石图标
    local gemicon = G_addSp(contentBkg, ccp(centerX, priceLb:getPositionY()), "IconGold.png", {anchorCcp=ccp(1,0.5), scale=1})
    -- 原价
    local initPrice = rewardSelcet.initPrice   
    local priceLb1 = G_addLb(contentBkg, ccp(centerX, priceLb:getPositionY() + G_getH(priceLb)/2), getlocal("ac_ryml_price1", {initPrice}), G_getLS(16, 14), {anchorCcp=ccp(0.5, 0), childNum = 5, fColor=ccc3(182, 99, 36)})
    -- 线
    local line = CCSprite:createWithSpriteFrameName("redline.jpg")
    line:setScaleX((priceLb1:getContentSize().width + 10)/line:getContentSize().width)
    line:setScaleY(0.5)
    line:setAnchorPoint(ccp(0.5, 0.5))
    line:setPosition(ccp(centerX, priceLb1:getPositionY() + G_getH(priceLb1)/2))
    contentBkg:addChild(line,5)

    local canbuylb = G_addWrapLb(contentBkg, ccp(centerX, btnY + 30), getlocal("activity_vipRight_can_buy", {personalBuyNumLeft.."/"..rewardSelcet.limit}), G_getLS(18, 14), 300, {anchorCcp=ccp(0.5, 0), lbType="center",childNum=6})
    if acAppear == 2 then
        btnBuy:setPositionY(btnBuy:getPositionY() + 30)
        priceLb:setPositionY(priceLb:getPositionY() + 20)
        priceLb:setFontSize(G_getLS(16,14))
        gemicon:setPositionY(priceLb:getPositionY())
        gemicon:setScale(0.8)
        priceLb1:setPositionY(priceLb:getPositionY() + G_getH(priceLb)/2)
        line:setPositionY(priceLb1:getPositionY() + G_getH(priceLb1)/2)
        canbuylb:setPositionY(canbuylb:getPositionY() + 20)
    elseif acAppear == 3 then
        -- 现价
        priceLb:setFontSize(G_getLS(16,14))
        priceLb:setPositionY(btnY - 10)
        gemicon:setPositionY(priceLb:getPositionY())
        -- 原价
        priceLb1:setPositionY(priceLb:getPositionY() + G_getH(priceLb)/2)
        line:setPositionY(priceLb1:getPositionY() + G_getH(priceLb1)/2)
        -- 剩余购买次数
        canbuylb:setPositionY(btnY + 25)
        if personalBuyNumLeft > 0 then
            canbuylb:setColor(G_ColorGreenNew)
        else
            canbuylb:setColor(G_ColorRed)
        end

    end
    self:initSmallItems(contentBkg, contentBkgSize)

    -- 领返钻的按钮
    local function getGem()
        -- 没到领取时间
        if acWrtgVoApi:checkCanGetGem() == false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wrtg_lb12"),30)
            do return end
	    end
        -- 数量不够
        if canGetGemNum <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wrtg_lb13"),30)
            do return end
	    end
        -- 已领取
        if curGetGemNum > 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage10007"),30)
            do return end
        end

        local function getCallBack()
            self:updateUI()
            -- playerVoApi:setGems(playerVoApi:getGems()+canGetGemNum)
        end
        acWrtgVoApi:getGem(canGetGemNum, getCallBack)
    end
    local gembtnsp1 = "ac_wrtg_btnGet.png"
    local gembtnsp2 = "ac_wrtg_btnGet_down.png"
    local ppstr = "ac_wrtg_bubbleGet.png"
    if acAppear == 2 or acAppear == 3 then
        gembtnsp1 = "ac_wrtg_btnGet_v2.png"
        gembtnsp2 = "ac_wrtg_btnGet_v2.png"
        ppstr = "ac_wrtg_bubbleGet_v"..acAppear..".png"
    end
    local btnGetGem = G_addBtn(cell, self.layerNum, ccp(G_SW - 10, 35), "", gembtnsp1, gembtnsp2, getGem, {anchorCcp=ccp(1, 0)})
    -- 气泡背景
    local spBubble=G_addSp(cell, ccp(G_SW - 5, 115), ppstr, {anchorCcp=ccp(1, 0)})
    if acAppear == 2 then
        spBubble:setPositionY(95)
    end
    -- 返还钻石数量的lb
    G_addWrapLb(spBubble, ccp(G_getW(spBubble)/2, G_getH(spBubble)), canGetGemNum, G_getLS(18, 14), 80, {anchorCcp=ccp(0.5, 1), lbType="center"})
end

-- 折扣艺术字
function acWrtgTab1:setZheNum(parent, zheNum, iconScale)

    local sellIcon = CCSprite:createWithSpriteFrameName("vipshop2_red.png")
    sellIcon:setAnchorPoint(ccp(0.5, 0.5))
    sellIcon:setPosition(10, G_getH(parent)-10)
    local scale = 1
    if iconScale then
        scale = 1/iconScale
    end
    sellIcon:setScale(scale)
    parent:addChild(sellIcon,10)

    local saleNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function( ... ) end)
    sellIcon:addChild(saleNumBg)

    local midY = saleNumBg:getContentSize().height*0.5+4
    local scale=0.6
    local spPic="ac_zglb_red_"
    -- local sp=G_addSp(saleNumBg, ccp(0,midY), spPic.."10.png", {anchorCcp=ccp(0,0.5)})
    -- local sx=sp:getPositionX()+sp:getContentSize().width*scale
    -- sp:setScale(scale)
    local sx = 0

    local len = string.len(zheNum)
    for i=1,len do
        local picStr=spPic..string.sub(zheNum, i, i)..".png"
        local sp2=G_addSp(saleNumBg, ccp(sx,midY), picStr, {anchorCcp=ccp(0,0.5)})
        sp2:setScale(scale)
        sx = sp2:getPositionX()+sp2:getContentSize().width*scale
    end

    local sp=G_addSp(saleNumBg, ccp(sx,midY), spPic.."11.png", {anchorCcp=ccp(0,0.5)})
    sp:setScale(scale)
    sx = sp:getPositionX()+sp:getContentSize().width*scale
    saleNumBg:setContentSize(CCSizeMake(sx,sp:getContentSize().height*scale))
    saleNumBg:setAnchorPoint(ccp(0.5,0.5))
    saleNumBg:setPosition(sellIcon:getContentSize().width*0.5,sellIcon:getContentSize().height*0.5)
    saleNumBg:setRotation(-15)
    saleNumBg:setOpacity(0)
end

-- 一圈小道具图标
function acWrtgTab1:initSmallItems(parent, contentBkgSize)
    local vo = acWrtgVoApi:getAcVo()
    local acAppear = 1
    if vo and vo.version then
        acAppear = vo.version
    end
    local centerY = contentBkgSize.height/2
    local centerX = contentBkgSize.width/2
    -- 上边那一排最左侧是第一个位置
    -- local posTb = {ccp(80, centerY + 95),
    --                ccp(175, centerY + 212),
    --                ccp(centerX, contentBkgSize.height - 50),
    --                ccp(contentBkgSize.width - 140, centerY + 210),
    --                ccp(contentBkgSize.width - 42, centerY + 90),
    --                ccp(68, centerY - 68),
    --                ccp(centerX - 153, centerY - 206),
    --                ccp(centerX, 50),
    --                ccp(contentBkgSize.width - 125, centerY - 204), 
    --                ccp(contentBkgSize.width - 33, centerY - 66)}

    local posTb = {
        ccp(centerX - 235, centerY + 95),
        ccp(centerX - 140, centerY + 212),
        ccp(centerX, centerY + 258),
        ccp(centerX + 143, centerY + 210),
        ccp(centerX + 242, centerY + 88),
        ccp(centerX + 252, centerY - 64),
        ccp(centerX + 160, centerY - 202),
        ccp(centerX, centerY - 257),
        ccp(centerX - 153, centerY - 206), 
        ccp(centerX - 248, centerY - 68)
    }
    if acAppear == 3 then
        posTb = {
            ccp(centerX - 235, centerY + 70),
            ccp(centerX - 140, centerY + 180),
            ccp(centerX, centerY + 230),
            ccp(centerX + 143, centerY + 180),
            ccp(centerX + 242, centerY + 70),
            ccp(centerX + 252, centerY - 75),
            ccp(centerX + 160, centerY - 190),
            ccp(centerX, centerY - 235),
            ccp(centerX - 153, centerY - 190), 
            ccp(centerX - 248, centerY - 75)
        }
    end

    local shopList = vo.acCfg.shopList
    local iconTb = {}
    for i = 1, #shopList do
        local shopCfg = shopList[i]
        if shopCfg then
            local item = FormatItem(shopCfg.r)[1]
            local function itemClick(tag)
                self.selectItemIndex = tag
                self:updateUI()
            end
            -- 道具图标底下的圈
            local frameStr = "ac_wrtg_iconTopFrame.png"
            if acAppear > 1 then
                frameStr = "ac_wrtg_iconTopFrame_v"..acAppear..".png"
            end
            if shopCfg.group == 2 then
                frameStr = "ac_wrtg_iconBottomFrame.png"
                if acAppear > 1 then
                    frameStr = "ac_wrtg_iconBottomFrame_v"..acAppear..".png"
                end
            end
            G_addSp(parent, posTb[i], frameStr, {anchorCcp=ccp(0.5, 0.5), childNum=1})
            local icon, iconScale = G_addItem(parent, self.layerNum, posTb[i], 70, item, {anchorCcp=ccp(0.5,0.5), childNum=2, touchNum=3, callFun=itemClick, tag=i, showFdj=true, isShowTip=false})
            
            local numLabel = GetTTFLabel("x"..FormatNumber(item.num), 20/iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 5)
            icon:addChild(numLabel, 1)

            -- 当前折扣
            local discount = acWrtgVoApi:getPriceIndex(i) -- 当前是第几当价位
            local zheNum = shopCfg.discount[discount] -- 当前折扣
    
            -- 打折数字
            if zheNum < 1 then
                self:setZheNum(icon, zheNum * 100, iconScale)
            end
            
            -- 选中框
            if i == self.selectItemIndex then
                local selectstr = "ac_wrtg_itemSelect.png"
                if acAppear > 1 then
                    selectstr = "ac_wrtg_itemSelect_v"..acAppear..".png"
                end
                local selFrame = G_addSp(parent, posTb[i], selectstr, {anchorCcp=ccp(0.5,0.5), childNum=1})
                if acAppear == 1 then
                    selFrame:setRotation(36*(i-3))
                end
            end
        end
    end

end

-- 个人购买log
function acWrtgTab1:showLogDialog()
    local function requestCallback(logList)
        local sd = acWrtgBuyLogDialog:new()
        sd:init(self.layerNum+1,CCSizeMake(530, 700),logList)
    end
    acWrtgVoApi:log(requestCallback)
end

function acWrtgTab1:tick()
    if acWrtgVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    self.refreshNum=self.refreshNum+1
    if self.refreshNum >= 60 then
        self:refreshData()
    end
end

function acWrtgTab1:refreshData()
    local function refreshFunc()
        self.refreshNum = 0
        self:updateUI()
    end
    acWrtgVoApi:requestInitData(refreshFunc)
end

function acWrtgTab1:updateUI()
    local acVo = acWrtgVoApi:getAcVo()
    if acVo ~= nil then
        -- if self.parent.curScoreLb then -- 刷新积分值标签
        --     local curScore = acVo.tscore
        --     self.parent.curScoreLb:setString(getlocal("ac_wrtg_lb2", {curScore}))
        -- end
        if self ~= nil and self.tv ~= nil then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acWrtgTab1:dispose()
    self.selectItemIndex = nil
    self.refreshNum = nil
    self.layerNum = nil
    self.tvH = nil
    self.tv = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

