acJzzzTab2=commonDialog:new()

function acJzzzTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acJzzzTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acJzzzTab2:initTableView()
    local vo=acJzzzVoApi:getAcVo()
    local cfg=vo.acCfg.exchangeRewardList
    local oneH=180
    local titleH=90

    self.jfLb=G_addLb(self.bgLayer, ccp(G_SW*0.5, G_SH-225), getlocal("ac_jzzz_lb16",{vo.s}), G_getLS(20,18), {anchorCcp=ccp(0.5,1)})

    self.tvW=G_SW
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    local function getCellHFun(idx)
        return titleH+math.ceil(#cfg[idx+1]/4)*oneH
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,120), self.layerNum, CCSizeMake(self.tvW, G_SH-380), callFun, callFun2, 100, #cfg, {getCellHFun=getCellHFun})

    local function reFun()
        self:updateUI()
    end
    if vo.c~=1 then
        local moneyNum=G_getMoney_ac(vo.acCfg.needCharge)
        local payCfg=G_getPayCfg("platCfgStoreCfg")
        local mType=payCfg.moneyType[GetMoneyName()]
        local costStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
        G_addLb(self.bgLayer, ccp(G_SW*0.5, 80), costStr, 20, {anchorCcp=ccp(0.5,0)})
        local function buyFun()
            local td = acJzzzLvRdDialog:new()
            td:init(self.layerNum+2,reFun)
        end
        G_addBtn(self.bgLayer, self.layerNum+1, ccp(G_SW*0.5, 20), getlocal("ac_jzzz_lb1"), "ac_common_btn3.png", "ac_common_btn4.png", buyFun, {anchorCcp=ccp(0.5,0)})
    end
end

function acJzzzTab2:tvHandler(cell,idx,cellH)
    local vo=acJzzzVoApi:getAcVo()
    local cfg=vo.acCfg
    local bcfg=cfg.exchangeRewardList[idx+1]

    G_addScale9Sp(cell, ccp(15, cellH), "ac_jzzz_cellBkg.png", CCRect(280, 150, 2, 2), CCSizeMake(G_SW-30, cellH-5), {anchorCcp=ccp(0,1)} )
    local titleSp=G_addSp(cell, ccp(10,cellH), "ac_jzzz_t"..(idx+1)..".png", {anchorCcp=ccp(0,1)})
    G_addSp(titleSp, ccp(-10, G_getH(titleSp)+20), "ac_jzzz_b"..(idx+1)..".png", {anchorCcp=ccp(0,1), childNum=2, scale=0.8} )
    G_addWrapLb(titleSp, ccp(50, G_getH(titleSp)*0.5), getlocal("ac_jzzz_lb10", {vo.cNum, cfg.groupNeedDraw[idx+1]}), G_getLS(20,16), G_SW-100, {anchorCcp=ccp(0,0.5), lbType="center"})

    for k,v in pairs(bcfg) do
        local oneW=150
        local oneH=180
        local sx=25+math.floor((k-1)%4)*(oneW)
        local sy=cellH-(math.ceil(k/4)-1)*oneH-60
        local buyNum=vo.shop[idx+1][k]
        self:addItemSp(cell, v, sx, sy, oneW, oneH, buyNum, idx+1, k)
    end
end

function acJzzzTab2:addItemSp(cell, cfg, sx, sy, oneW, oneH, buyNum, ixs, ixs2)
    local vo=acJzzzVoApi:getAcVo()
    local bkgSp=G_addScale9Sp(cell, ccp(sx, sy), "ac_jzzz_mbkg.png", CCRect(9, 9, 2, 2), CCSizeMake(132, 172), {anchorCcp=ccp(0,1)} )
    local bw=G_getW(bkgSp)
    local bh=G_getH(bkgSp)
    local maxLimit=9999999
    local limit=cfg.limit or maxLimit
    local needNum=vo.c==1 and cfg.chargeNeedScore or cfg.needScore
    
    local costItem=FormatItem(cfg.r)[1]
    local icon,scale=G_addItem(bkgSp, self.layerNum, ccp(132*0.5,bh-12), 80, costItem, {anchorCcp=ccp(0.5,1), touchNum=2})

    local numLb=GetTTFLabel("x"..FormatNumber(costItem.num),20)
    numLb:setAnchorPoint(ccp(0,0))
    numLb:setScale(1/scale)
    numLb:setPosition(5,5)
    icon:addChild(numLb)

    G_showPropDetail2(costItem.key,icon,nil,nil,self.layerNum)

    if vo.cNum<cfg.unlockNeed then
        G_addLb(bkgSp, ccp(bw*0.5, bh-92), getlocal("boatSkin_status1"), G_getLS(20,16), {anchorCcp=ccp(0.5,1), fColor=G_ColorRed})
    else
        if limit<maxLimit then
            G_addLb(bkgSp, ccp(bw*0.5, bh-92), (cfg.limit-buyNum).."/"..cfg.limit, 20, {anchorCcp=ccp(0.5,1)})
        else
            G_addLb(bkgSp, ccp(bw*0.5, bh-92), getlocal("ac_jzzz_lb21"), 25, {anchorCcp=ccp(0.5,1)})
        end
    end

    local function exFun()
        local function sureFun(buyNum)
            print(buyNum)
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.jzzz then
                    acJzzzVoApi:updateData(sData.data.jzzz)
                    FormatItem2(sData.data.jzzz.reward, true, true)
                    self:updateUI()

                    G_dadian2("acJzzz_ex_"..ixs.."_"..ixs2, buyNum)
                end
            end
            socketHelper:jzzz_shop(ixs, ixs2, buyNum, realSwitchSubTab)
        end

        local td = acJzzzExDialog:new()
        local costBuyNum=math.floor(vo.s/needNum)
        local canBuyNum=limit-buyNum
        local maxNum=math.min(canBuyNum,costBuyNum)
        td:init(self.layerNum+1,sureFun,1,maxNum,needNum)
    end
    local btn=G_addBtn(bkgSp, self.layerNum, ccp(5, 5), "x"..needNum, "ac_jzzz_btn3.png", "ac_jzzz_btn4.png", exFun, {anchorCcp=ccp(0,0)})
    
    if limit<maxLimit and (buyNum>=cfg.limit or vo.s<needNum) then
        btn:setEnabled(false)
    end
    if vo.cNum<cfg.unlockNeed then
        btn:setEnabled(false)
    end
end

function acJzzzTab2:updateUI()
    local vo = acJzzzVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        self.jfLb:setString(getlocal("ac_jzzz_lb16",{vo.s}))
    end
end

function acJzzzTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
