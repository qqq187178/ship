acHwsrTab1=commonDialog:new()

function acHwsrTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acHwsrTab1:init(layerNum,parent)
    local vo = acHwsrVoApi:getAcVo()
    local acCfg = acHwsrVoApi:getCfg()

    self.glow1Tb = {}
    self.glow2 = 0
    
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.appear = vo.appear
    local str = "ac_hwsr_banner.png"
    local infoStr = "ac_hwsr_info"
    local banner = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), str, {anchorCcp=ccp(0.5,1),childNum=-1})

    local lb1,lb2 = G_addAcTime(banner, vo.st, vo.acEt, ccp(G_getW(banner)/2,G_getH(banner)-90), {anchorCcp=ccp(0.5,0.5),type=0,childNum=99})
    lb1:setColor(G_textColor)
    G_addInfoBtn(banner, self.layerNum, ccp(G_getW(banner)-5,G_getH(banner)-90), 4, infoStr, {anchorCcp=ccp(1,0.5),touchNum=9,childNum=99})

    self:initTableView()
    return self.bgLayer
end

function acHwsrTab1:initTableView()
    local vo = acHwsrVoApi:getAcVo()
    local acCfg = acHwsrVoApi:getCfg()

    G_addWrapLb(self.bgLayer, ccp(10,G_SH-270), getlocal("ac_hwsr_lb1"), G_getLS(20,18), 360, {anchorCcp = ccp(0,0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter, fColor = G_ColorWhite})
    G_addWrapLb(self.bgLayer, ccp(30,G_SH-330), getlocal("ac_hwsr_lb2"), G_getLS(30,20),G_getLS(400,320),{ anchorCcp = ccp(0, 0.5),fColor = ccc3(140,90,36),childNum=5, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

    self:refreshShopList()

    self.lNum = 3
    local len=math.ceil(#self.shopList/self.lNum)
    local cellH=210
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(0,100), self.layerNum, CCSizeMake(G_SW, G_SH-565), callFun, callFun2, cellH, len)

    self:showOther()
end

function acHwsrTab1:showOther()
    if self ~= nil and self.rNode ~= nil then
		self.rNode:removeFromParentAndCleanup(true)
		self.rNode = nil
	end

	self.rNode = CCNode:create()
	self.rNode:setPosition(0,0)
	self.bgLayer:addChild(self.rNode)

    local vo = acHwsrVoApi:getAcVo()
    local acCfg = acHwsrVoApi:getCfg()

    local rItem = FormatItem(acCfg.aprop)[1]
    local function refreshShop()
        local vo = acHwsrVoApi:getAcVo()
        local freeFlag = 1
        if vo.freeFlag == nil or tonumber(vo.freeFlag) < acCfg.free then
            freeFlag = 1
        else
            freeFlag = nil
            if acHwsrVoApi:getPropNum(rItem.key) < rItem.num then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newTech_pNotEnought"),30)
                do return end
            end
        end

        local function secondConfirm()
            local function callBack()
                for i = 1, acCfg.maxnum, 1 do
                    self.glow1Tb[i] = 1
                end
                self.glow2 = 0
                self:updateUI()
            end
            acHwsrVoApi:refresh(freeFlag,callBack)
        end

        if freeFlag then
            secondConfirm()
        else
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),secondConfirm,getlocal("dialog_title_prompt"),getlocal("ac_hwsr_lb3",{rItem.num,rItem.name}),nil,self.layerNum+1) 
        end
    end

    local btnStr = getlocal("ac_hwsr_btnLb1")
    local numStr = acHwsrVoApi:getPropNum(rItem.key)
    local numPos,numAnchor = ccp(G_SW/2 + 123,45), ccp(0,0.5)
    if vo.freeFlag == nil or tonumber(vo.freeFlag) < acCfg.free then
        numStr = getlocal("daily_lotto_tip_2")
        numPos = ccp(G_SW/2,90)
        numAnchor = ccp(0.5,0.5)
    else
        local acItem = G_addItem(self.rNode, self.layerNum, ccp(G_SW/2 + 120,45), 40, rItem, {anchorCcp = ccp(1,0.5),isShowNum=false,touchNum=3,isNoBg=true})
    end
    G_addLb(self.rNode, numPos, numStr, 22,{ anchorCcp = numAnchor,fColor = G_ColorWhite,childNum=5})

    G_addBtn(self.rNode, self.layerNum, ccp(G_SW/2,70), btnStr,"newUI_btn5.png", "newUI_btn5.png", refreshShop, {anchorCcp=ccp(0.5,1), scale=1,fsize=G_getLS(22,16)/1})
end

function acHwsrTab1:tvHandler(cell,idx,cellH)
    local vo = acHwsrVoApi:getAcVo()
    local acCfg = acHwsrVoApi:getCfg()

    local bgW,bgS = 152,50
    local startPosX = (G_SW - ((bgW + bgS) * (self.lNum - 1))) / 2
    for i = 1, 3, 1 do
        local shopCfg = acCfg.poolall[self.shopList[idx * 3 + i]]
        if shopCfg then
            local item = FormatItem(shopCfg[1])[1]
            local disCount,price,disQ = shopCfg[4],shopCfg[2],shopCfg[8]
            if vo.discountList and type(vo.discountList) == "table" and table.contains(vo.discountList,idx * 3 + i) then
                disCount,price,disQ = shopCfg[5],shopCfg[3],shopCfg[9]
            end
            local rewardPool = shopCfg[6]
            local costItem
            for k, v in pairs(acCfg.poolinf) do
                if v.pool == rewardPool then
                    costItem = FormatItem(v.type)[1]
                    break
                end
            end
            costItem.num = price
            
            local itemBg = G_addSp(cell, ccp(startPosX, cellH/2), "ac_hwsr_itemBg.png", {anchorCcp = ccp(0.5,0.5)})

            if self.glow1Tb[idx * 3 + i] == 1 then
                G_addOneEff(itemBg, ccp(G_getW(itemBg)*0.5, G_getH(itemBg)*0.5 + 8), 9, "ac_hwsr_glow1_", {scale=0.90,childNum=5,startIdx=0,anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
                self.glow1Tb[idx * 3 + i] = 0
            end


            local disCountSp
            if disCount < 1 then
                disCountSp = G_addSp(itemBg, ccp(30,G_getH(itemBg)-10), "ac_hwsr_discount_"..disQ.."_"..((1 - disCount) * 100)..".png", {anchorCcp = ccp(0.5,0.5),scale = 0.33})
            end

            if (idx * 3 + i == self.glow2) and disCountSp then
                disCountSp:setScale(1)
                disCountSp:setOpacity(0)

                local scaleTo1 = CCScaleTo:create(0.2,0.27,0.27)
                local fadeTo = CCFadeTo:create(0.2,255)
                local scaleTo2=CCScaleTo:create(0.1,0.33,0.33)
                local function glow1()--角标
                    G_addOneEff(itemBg, ccp(30,G_getH(itemBg)-10), 7, "ac_hwsr_glowSP_", {childNum=6,startIdx=0,anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE},isblend=false})
                end
                local function glow2()--全覆盖
                    G_addOneEff(itemBg, ccp(G_getW(itemBg)*0.5, G_getH(itemBg)*0.5), 9, "ac_hwsr_glow2_", {scale=0.93,childNum=5,startIdx=0,anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE},isblend=true})
                end
            
                local callFuncglow1=CCCallFunc:create(glow1)
                local callFuncglow2=CCCallFunc:create(glow2)

                local carray1=CCArray:create()
                carray1:addObject(scaleTo1)
                carray1:addObject(fadeTo)
                local spa1=CCSpawn:create(carray1)

                local carray2=CCArray:create()
                carray2:addObject(spa1)
                carray2:addObject(callFuncglow1)
                carray2:addObject(scaleTo2)
                carray2:addObject(callFuncglow2)
                local seq1=CCSequence:create(carray2)
                disCountSp:runAction(seq1)

                self.glow2 = 0
            end

            G_addItem(itemBg, self.layerNum, ccp(G_getW(itemBg)/2,100), 90, item, {anchorCcp = ccp(0.5,0.5),isShowNum=true,touchNum=3})

            local curNum = 0
            local needNum = costItem.num
            local function buyItem()
                if curNum < needNum then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newTech_pNotEnought"),30)
                    do return end
                end
                local function callBack(data)
                    if data.did then
                        self.glow2 = tonumber(data.did)
                    else
                        self.glow2 = 0
                    end
                    local vo = acHwsrVoApi:getAcVo()
                    if not vo.buyList or not next(vo.buyList) then
                        for i = 1, acCfg.maxnum, 1 do
                            self.glow1Tb[i] = 1
                        end
                    end

                    self.parent:updateUI()

                    G_dadian2("ac_hwsr_shop_"..(self.shopList[idx * 3 + i]), 1)
                end

                local function secondConfirm()
                    acHwsrVoApi:buy(idx * 3 + i,costItem,callBack)
                end

                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),secondConfirm,getlocal("dialog_title_prompt"),getlocal("acYlc_lb15",{costItem.num, costItem.name}),nil,self.layerNum+1) 
            end
            local btnStr = ""
            if vo.buyList and type(vo.buyList) == "table" and table.contains(vo.buyList,idx * 3 + i) then
                btnStr = getlocal("soldOut")
            end
            local buyBtn = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2,19), btnStr, "ac_hwsr_shopBtn.png", "ac_hwsr_shopBtn.png", buyItem, {anchorCcp=ccp(0.5,0.5),scale=1})

            if costItem.key == "gems" and costItem.type == "u" then
                costItem.pic = "IconGold.png"
                curNum = playerVoApi:getGems()
            elseif costItem.type == "p" then
                curNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(costItem.key)))      
            elseif costItem.type=="am" and costItem.key=="exp" then
                local armorMatrixInfo=armorMatrixVoApi:getArmorMatrixInfo()
                curNum = armorMatrixInfo.exp or 0
            end

            if vo.buyList and type(vo.buyList) == "table" and table.contains(vo.buyList,idx * 3 + i) then
                buyBtn:setEnabled(false)
            else
                local fColor = G_ColorWhite
                if curNum < needNum then
                    fColor = G_ColorRed
                end
                local cNumLb = G_addLb(itemBg, ccp(G_getW(itemBg)/2+10,19), costItem.num, 22,{ anchorCcp = ccp(0.5, 0.5),fColor = fColor,childNum=5})
                local cIcon = G_addItem(cNumLb, self.layerNum, ccp(-2,G_getH(cNumLb)/2), 30, costItem, {anchorCcp = ccp(1,0.5),isShowNum=false,touchNum=0,childNum=5,isNoBg=true})
            end

            startPosX = startPosX + bgW + bgS
        end
    end
    
end

function acHwsrTab1:refreshShopList()
    local vo = acHwsrVoApi:getAcVo()
    local acCfg = acHwsrVoApi:getCfg()

    self.shopList = vo.shopList
end

function acHwsrTab1:tick()

end

function acHwsrTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end

    if self and self.tv then
        self:refreshShopList()
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    self:showOther()
end

function acHwsrTab1:dispose()
    self.glow1Tb = {}
    self.glow2 = 0

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end