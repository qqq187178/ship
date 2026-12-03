-- 放大器共振 第2页 商店
acFdqgzDialogTab2={}

function acFdqgzDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/supplyShop/supplyShopImages")
	return nc
end

function acFdqgzDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acFdqgzDialogTab2:initContent()
    local vo = acFdqgzVoApi:getAcVo()
    local acCfg = acFdqgzVoApi:getCfg()
	local st, et = vo.st,vo.et
    local str = getlocal("activity_timeLabel") .. '\n' .. activityVoApi:getActivityTimeStr(st, et)
    G_addLb(self.bgLayer, ccp(G_SW*0.5, G_SH - 155), str, G_getLS(22,18), {anchorCcp=ccp(0.5,1), childNum=5, lbType="center"})
    
    G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-150), "acFdqgz_banner2.png", {anchorCcp=ccp(0.5,1), childNum=0})
    self:initTop()

    local paramTb = {nil,{acCfg.bigreward-1},{acCfg.spool[2], acCfg.bpool[2]},{acCfg.ranklim}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-190), 4, "acFdqgz_tab1_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5})

    local vo = acFdqgzVoApi:getAcVo()
    local acCfg = acFdqgzVoApi:getCfg()

    self:refreshShopList()

    self.lNum = 3
    local len=math.ceil(#self.shopList/self.lNum)
    local cellH=200
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(0,20), self.layerNum, CCSizeMake(G_SW, G_SH-480), callFun, callFun2, cellH, len)
end

function acFdqgzDialogTab2:initTop()
    local topBkg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-220), "acFdqgz_banner_tab2.png", {anchorCcp=ccp(0.5,1), childNum=0})
    local bw = G_getW(topBkg)
    local bh = G_getH(topBkg)
    local cfg = acFdqgzVoApi:getCfg()
    local pjLv, qualityNum = acFdqgzVoApi:getAcInfo()

    G_addWrapLb(topBkg, ccp(80,bh-60), getlocal("acFdqgz_tab2_lb1"), G_getLS(20,18), 260, {anchorCcp = ccp(0,0), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentBottom})
    G_addLb(topBkg, ccp(80, bh-60), qualityNum.."/"..cfg.qualim[1], 20, {anchorCcp=ccp(0,1), childNum=5, lbType="left", fColor=G_ColorGreenNew})

    local item = FormatItem(acFdqgzVoApi:getCfg().prop)[1]
    G_addWrapLb(topBkg, ccp(30,bh-135), getlocal("acFdqgz_tab2_lb3"), G_getLS(20,18), 160, {anchorCcp = ccp(0,0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentBottom})
    G_addItem(topBkg, self.layerNum, ccp(190, bh-135), 70, item, {anchorCcp = ccp(0,0.5),isShowNum=false,touchNum=3, isNoBg=true})

    G_addWrapLb(topBkg, ccp(360,bh-66), getlocal("acFdqgz_tab2_lb2"), G_getLS(20,18), 260, {anchorCcp = ccp(0,0), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentBottom})
    G_addLb(topBkg, ccp(360, bh-66), pjLv.."/"..cfg.lvlim[1], 20, {anchorCcp=ccp(0,1), childNum=5, lbType="left", fColor=G_ColorGreenNew})

    G_addWrapLb(topBkg, ccp(320,bh-150), getlocal("acFdqgz_tab2_lb4"), G_getLS(20,18), 280, {anchorCcp = ccp(0,0), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentBottom})
    G_addSp(topBkg, ccp(450, bh-160), "acFdqgz_zkNum.png", {anchorCcp=ccp(0,1), childNum=0})

    local btn = G_addBtn(topBkg, self.layerNum, ccp(G_getW(topBkg)*0.5,10), getlocal("acFdqgz_tab2_btn_lb"), "newUI_btn5.png", "newUI_btn5.png", function()
            G_closeAllCommonDialog()
            tacticalVoApi:showMainDialog(self.layerNum)
     end, {useBtn6=true, anchorCcp=ccp(0.5, 0), touchNum=5, fsize=G_getLS(20,16)})
end

function acFdqgzDialogTab2:tvHandler(cell,idx,cellH)
    local vo = acFdqgzVoApi:getAcVo()
    local acCfg = acFdqgzVoApi:getCfg()

    local bgW,bgS = 152,50
    local startPosX = (G_SW - ((bgW + bgS) * (self.lNum - 1))) / 2
    for i = 1, 3, 1 do
        local itemIdx = idx * 3 + i
        local shopCfg = self.shopList[itemIdx]
        if shopCfg then
            local item = FormatItem(shopCfg.reward)[1]
            local itemBg = G_addSp(cell, ccp(startPosX, cellH/2), "supplyShop_itemBg.png", {anchorCcp = ccp(0.5,0.5)})
            local bNum = vo.b and vo.b["i"..itemIdx] or 0
            local limitNum = shopCfg.lim

            G_addItem(itemBg, self.layerNum, ccp(G_getW(itemBg)/2,120), 90, item, {anchorCcp = ccp(0.5,0.5),isShowNum=true,touchNum=3})
            local numLb = G_addLb(itemBg, ccp(G_getW(itemBg)/2,55), (limitNum-bNum).."/"..limitNum, 22,{ anchorCcp = ccp(0.5, 0.5)})

            local curNum = playerVoApi:getGems()
            local needNum = shopCfg.cost
            local function buyItem()
                if curNum < needNum then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage9102"),30)
                    do return end
                end
                local function callBack(data)
                    self:updateUI()
                end

                local function secondConfirm()
                    acFdqgzVoApi:requestBuyShopItem(callBack,itemIdx,1)
                end

                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),secondConfirm,getlocal("dialog_title_prompt"),getlocal("ac_jhxg_lb4",{needNum}),nil,self.layerNum+1) 
            end
            local btnStr = needNum
            local btn = G_addBtn(itemBg, self.layerNum+1, ccp(G_getW(itemBg)*0.5,19), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyItem, {useBtn6=true, anchorCcp=ccp(0.5, 0.5), childNum=0, touchNum=2, fsize=G_getLS(20,16)})

            -- G_addSp(itemBg, ccp(G_getW(itemBg)*0.5,19), "supplyShop_btn_itemBuy.png", {anchorCcp=ccp(0.5,0.5), childNum=0, layerNum=self.layerNum+1, touchNum=2, callFun=buyItem})
            local btnIcon = G_addSp(btn, ccp(0,G_getH(btn)*0.5), "IconGold.png", {anchorCcp=ccp(0.5,0.5), childNum=0})
            local btnLb = G_addLb(btn, ccp(0,G_getH(btn)*0.5), btnStr, 22,{ anchorCcp = ccp(0, 0.5),fColor = curNum<needNum and G_ColorRed, childNum=5})
            local bx = (G_getW(btn)-G_getW(btnIcon)-G_getW(btnLb))*0.5+5
            btnIcon:setPositionX(bx)
            btnLb:setPositionX(bx + G_getW(btnIcon)-5)

            if bNum>=limitNum then
                btn:setEnabled(false)
                numLb:setColor(G_ColorRed)
            end

            
            -- if vo.buyList and type(vo.buyList) == "table" and table.contains(vo.buyList,idx * 3 + i) then
            --     buyBtn:setEnabled(false)
            -- end

            startPosX = startPosX + bgW + bgS
        end
    end
    
end

function acFdqgzDialogTab2:refreshShopList()
    local vo = acFdqgzVoApi:getAcVo()
    local acCfg = acFdqgzVoApi:getCfg()

    self.shopList = acCfg.shopList
end


function acFdqgzDialogTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end

    if self and self.tv then
        self:refreshShopList()
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acFdqgzDialogTab2:dispose()
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rp("public/supplyShop/supplyShopImages")
end
