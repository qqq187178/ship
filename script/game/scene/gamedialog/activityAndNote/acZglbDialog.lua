acZglbDialog=commonDialog:new()

function acZglbDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.sid=1--第几页
    self.sidTb={{},{},{},{},{},{},{}}--选择的物品集合
    self.isLock=false
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinister.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon3.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon4.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon5.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon6.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroministerEff1.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroministerEff2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroministerEff3.plist")
  
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end 

function acZglbDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.zglb then
            acZglbVoApi:updateData(sData.data.zglb)
            
            self:getCache()
            self:initTitle()
            self:updateUI()
        end
    end
    socketHelper:zglb_refresh(realSwitchSubTab)
end

function acZglbDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo=acZglbVoApi:getAcVo()
    local cfg=vo.acCfg
    local sy = G_VisibleSizeHeight-120

    -- G_addAcTime(self.bgLayer, vo.st, vo.et, ccp(G_VisibleSizeWidth*0.5,sy), {type=1, fsize=22, fColor=G_textColor})

    local titleBkg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,sy), "ac_zglb_bkg6.png", {anchorCcp=ccp(0.5,0.5)})
    titleBkg:setScaleY(1.5)

    G_addAcTime(self.bgLayer, vo.st, vo.et, ccp(titleBkg:getPositionX(),titleBkg:getPositionY()+10), {anchorCcp=ccp(0.5,0.5), type=1})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth-50, titleBkg:getPositionY()), 4, "ac_zglb_info", {paramTb={{cfg.selectNum[1]},{},{cfg.buyLimit[1]}}})

    G_addWrapLb(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-200), getlocal("ac_zglb_lb4"), G_getLS(18,16), 600,{anchorCcp=ccp(0.5,0.5),lbType="left",fColor=G_ColorYellow})
    G_addWrapLb(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-260), getlocal("ac_zglb_lb10"), G_getLS(18,16), 600,{anchorCcp=ccp(0.5,0.5),lbType="left",fColor=G_ColorYellow})

    local cellH=sy - 200
    local len=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,25), nil, CCSizeMake(G_VisibleSizeWidth, cellH), callFun, callFun2, cellH, len)
end

function acZglbDialog:tvHandler(cell,idx,cellH)
    local vo=acZglbVoApi:getAcVo()
    local cfg=vo.acCfg
    local function btnHandler(a,b,tag)
        self.sid=tag
        self:updateUI()
    end
    local totalW=(#cfg.rechargeSection)*110
    for k,v in pairs(cfg.rechargeSection) do
        local btnColor=ccc3(101,227,254)
        local btnH=60
        local btnPic="ac_zglb_btn1.png"
        local isMask=true
        if self.sid==k then
            btnH=69
            btnColor=nil
            btnPic="ac_zglb_btn2.png"
            isMask=false
        end
        local btnW=620/4-6
        local sx=10
        local btn=G_addScale9Sp(cell, ccp(sx+(k-1)*(btnW+6),cellH-10), btnPic, CCRect(48,1,1,1), CCSizeMake(btnW,btnH), {tag=k,anchorCcp=ccp(0,1), layerNum=self.layerNum, callFun=btnHandler, childNum=5})
        local maskSp=acZglbVoApi:getZheSp(btn, cfg.showDiscount[k], k~=#cfg.rechargeSection, btnW)
        maskSp:setVisible(isMask)

        local btnPrice=acZglbVoApi:getBtnPrice(v)
        G_addLb(btn, ccp(btn:getContentSize().width*0.5, btn:getContentSize().height-35), btnPrice, 20, {anchorCcp=ccp(0.5,0.5), fColor=btnColor})
    end

    self.tv2H=cellH-340
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, self.tv2H))
    backSprie:setPosition(ccp(10, cellH-70))
    backSprie:setAnchorPoint(ccp(0, 1))
    cell:addChild(backSprie)

    local cellH2=math.ceil((#cfg.shopList[self.sid])/4)*G_getLS(150,180)+20
    local len=1
    local function callFun(cell2,idx2,cellH2)
        self:tvHandler2(cell2,idx2,cellH2)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    G_addTv(cell, ccp(0,backSprie:getPositionY()-self.tv2H+10), self.layerNum, CCSizeMake(G_VisibleSizeWidth, self.tv2H-30), callFun, callFun2, cellH2, len, {childNum=3})

    local bkg = G_addSp_noPlist(cell, "public/aczglb_bkg.jpg", ccp(G_VisibleSizeWidth*0.5,0), {anchorCcp=ccp(0.5,0)})

    local titleBkg=G_addSp(bkg, ccp(G_VisibleSizeWidth*0.5,bkg:getContentSize().height), "ac_double112018_bkg3.png", {anchorCcp=ccp(0.5,0)})

    G_addLb(titleBkg, ccp(titleBkg:getContentSize().width*0.5, titleBkg:getContentSize().height*0.5), getlocal("ac_zglb_lb3"), 22, {anchorCcp=ccp(0.5,0.5)})

    local function cancelHandler(tag)
        if self.isLock==true then
            do return end
        end
        for k,v in pairs(self.sidTb[self.sid]) do
            if v==tag then
                table.remove(self.sidTb[self.sid],k)
                self:setCache()
                self:updateUI()
                return
            end
        end
    end

    local len=cfg.selectNum[self.sid]
    local posTb1={0.5}
    local posTb2={0.3, 0.7}
    local posTb3={0.25, 0.5, 0.75}
    local posTb4={0.15, 0.38, 0.62, 0.85}
    local posTb={posTb1, posTb2, posTb3, posTb4}
    for i=1,len do
        local pos=posTb[len]
        local sp=G_addSp(bkg, ccp(G_VisibleSizeWidth*pos[i]-20,110), "ac_zglb_bkg4.jpg", {anchorCcp=ccp(0.5,0)})

        local hasNum=self.sidTb[self.sid][i]
        if hasNum then
            local rd=FormatItem(cfg.shopList[self.sid][hasNum].r)[1]
            G_addItem(sp, self.layerNum, ccp(sp:getContentSize().width*0.5,sp:getContentSize().height*0.5), 80, rd, {anchorCcp=ccp(0.5,0.5),isShowNum=true, isShowTip=false, tag=hasNum, callFun=cancelHandler, scale=0.8})
        end
    end

    local six=self:getPayData()
    local moneyNum=G_getMoney_ac(six)
    local getGoldNum=G_getGold_ac(six)
    local function clkHandler()
        local six=self:getPayData()
        if vo.b[self.sid]>vo.g[self.sid] then
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.zglb then
                    acZglbVoApi:updateData(sData.data.zglb)
                    FormatItem2(sData.data.zglb.reward, true ,true)

                    self.sidTb[self.sid]={}
                    self:setCache()
                    self:updateUI()
                end
            end
            socketHelper:zglb_get(self.sidTb[self.sid],self.sid,six,realSwitchSubTab)
        else
            if #self.sidTb[self.sid]<cfg.selectNum[self.sid] then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zglb_lb5",{cfg.selectNum[self.sid]}),30)
            else
                local parStr=(zgmatchCfg.zglb+six-1)
                parStr = parStr.."_"..self.sid
                for k,v in pairs(self.sidTb[self.sid]) do
                    parStr=parStr.."_"..v
                end
                if G_curPlatName() == "0" then
                    local function callBack()
                        G_closeAllCommonDialog()
                    end
                    socketHelper:jzpy_testPay(parStr,callBack)
                else
                    G_goZeroPay(six,parStr,self.layerNum)
                end
            end
        end
    end
    self.isLock=false
    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    local btnStr=getlocal("ac_zglb_lb1",{moneyNum,mType})
    if vo.b[self.sid]>vo.g[self.sid] then
        self.isLock=true
        btnStr=getlocal("ac_anniversary2_btn_get")
    elseif vo.g[self.sid]>=cfg.buyLimit[self.sid] then
        self.isLock=true
        btnStr=getlocal("ac_anniversary2_btn_got")
    end
    local btn=G_addBtn(bkg, self.layerNum, ccp(bkg:getContentSize().width*0.5, 70), btnStr, "ac_common_btn3.png", "ac_common_btn4.png", clkHandler,{anchorCcp=ccp(0.5,1)})
    if vo.b[self.sid]>vo.g[self.sid] then
    elseif vo.g[self.sid]>=cfg.buyLimit[self.sid]  then
        btn:setEnabled(false)--购买上限
    -- -- elseif vo.b[self.sid]<=vo.g[self.sid] then
    -- --     btn:setEnabled(false)--购买次数用完
    end 

    if tonumber(getGoldNum)>0 then
        local gemLb=G_addLb(bkg, ccp(10, 45), getlocal("ac_zglb_lb9",{getGoldNum}), G_getLS(22,18), {anchorCcp=ccp(0,0.5)})
        local addSpCcp=ccp(gemLb:getPositionX()+gemLb:getContentSize().width, gemLb:getPositionY())
        G_addSp(bkg, addSpCcp, "IconGold.png", {anchorCcp=ccp(0,0.5), scale=1})
    end
    local curNum=vo.g[self.sid]
    local maxNum=cfg.buyLimit[self.sid]
    G_addWrapLb(bkg, ccp(bkg:getContentSize().width-10,45), getlocal("ac_zglb_lb8",{math.max(0, maxNum-curNum), maxNum}), G_getLS(22,18), 160,{anchorCcp=ccp(1,0.5),lbType="center"})

    local selTb=self.sidTb[self.sid]    
    local price1=selTb[1] and cfg.shopList[self.sid][selTb[1]].yuanjia or 0
    local price2=selTb[2] and cfg.shopList[self.sid][selTb[2]].yuanjia or 0
    local price3=selTb[3] and cfg.shopList[self.sid][selTb[3]].yuanjia or 0
    local price4=selTb[4] and cfg.shopList[self.sid][selTb[4]].yuanjia or 0

    local function getPrice(priceNum)
        if G_isGermony() then
            priceNum = priceNum * zgmatchCfg.ger
        elseif G_getCurChoseLanguage()=="tw" then
            priceNum = priceNum * zgmatchCfg.tw
        elseif G_getCurChoseLanguage()=="ru" then
            priceNum = priceNum * zgmatchCfg.ru
        elseif G_getCurChoseLanguage()=="ja" then
            priceNum = priceNum * zgmatchCfg.ja
        elseif G_getCurChoseLanguage()=="ar" then
            priceNum = priceNum * zgmatchCfg.ar
        elseif platCfg.platCfgChoseEn[G_curPlatName()]=="en_na" then
            priceNum = priceNum * zgmatchCfg.us
        end

        priceNum = math.ceil(priceNum*100)/100
        return priceNum
    end

    price1=getPrice(price1)
    price2=getPrice(price2)
    price3=getPrice(price3)
    price4=getPrice(price4)

    local totalPrice=price1+price2+price3+price4
    local tplb=G_addLb(bkg, ccp(bkg:getContentSize().width*0.5, 90), getlocal("ac_zglb_lb6",{totalPrice}), 22, {anchorCcp=ccp(0.5,0.5),fColor=G_ColorYellow})

    local line = CCSprite:createWithSpriteFrameName("redline.jpg")
    line:setScaleX((tplb:getContentSize().width + 20) / 4)
    line:setPosition(tplb:getPositionX(), tplb:getPositionY())
    bkg:addChild(line,3)

    -- local btn2=G_addBtn(bkg, self.layerNum, ccp(G_VisibleSizeWidth*0.8, 70), "test", "ac_common_btn3.png", "ac_common_btn4.png", clkHandler,{anchorCcp=ccp(0.5,1)})
end

function acZglbDialog:tvHandler2(cell,idx,cellH2)
    local vo=acZglbVoApi:getAcVo()
    local cfg=vo.acCfg
    local posTb={0.15, 0.38, 0.62, 0.85}
    local cfgTb=cfg.shopList[self.sid]

    local function selectHalder(tag)
        if self.isLock==true then
            do return end
        end
        local isSed=false
        for k,v in pairs(self.sidTb[self.sid]) do
            if v==tag then
                -- self.sidTb[self.sid][k]=nil
                table.remove(self.sidTb[self.sid],k)
                self:setCache()
                self:updateUI()
                return
            end
        end
        if #self.sidTb[self.sid]<cfg.selectNum[self.sid] then
            table.insert(self.sidTb[self.sid], tag)
            self:setCache()
            self:updateUI()
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zglb_lb2",{cfg.selectNum[self.sid]}),30)
        end
    end

    local addH=G_getLS(160,180)
    for k,v in pairs(cfgTb) do
        local six=((k-1)%4)+1
        local siy=math.floor((k-1)/4)
        local sx=posTb[six]*G_VisibleSizeWidth
        local sy=cellH2-siy*addH
        local rd=FormatItem(cfgTb[k].r)[1]

        local showInfo = false
        if rd.type ~= "minister" then
            showInfo = true -- 内政官的道具信息弹板展示不对，做下特殊处理
        end

        local icon=G_addItem(cell, self.layerNum, ccp(sx,sy), 100, rd, {anchorCcp=ccp(0.5,1),isShowNum=true, isShowTip=false, tag=k, callFun=selectHalder, showFdj=showInfo})

        G_addSp(icon, ccp(3,3), "ac_yhhz_gou_bkg.png", {anchorCcp=ccp(0,0), scale=1.6})

        G_addWrapLb(cell, ccp(sx,sy-105), rd.name, G_getLS(20,14), 135,{anchorCcp=ccp(0.5,1),lbType="center"})

        for k2,v2 in pairs(self.sidTb[self.sid]) do
            if v2==k then
                G_addSp(icon, ccp(5,5), "ac_yhhz_gou.png", {anchorCcp=ccp(0,0)})
            end
        end
    end
end

function acZglbDialog:getPayData()
    local vo=acZglbVoApi:getAcVo()
    local cfg=vo.acCfg
    local payIdx=1
    for k,v in pairs(cfg.rechargeSection) do
        if k==self.sid then
            payIdx=v
        end
    end
    return payIdx
end

function acZglbDialog:updateUI()
    local vo = acZglbVoApi:getAcVo()
    local cfg = vo.acCfg
    if self.tv then
        -- local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        -- self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acZglbDialog:update()
    self:getCache()
    if self and self.updateUI then
        self:updateUI()
    end
end

function acZglbDialog:getIdxBy(idx)
    local vo=acZglbVoApi:getAcVo()
    local cfg=vo.acCfg
    local payIdx=1
    for k,v in pairs(cfg.rechargeSection) do
        if v==idx then
            payIdx=k
        end
    end
    return payIdx
end

function acZglbDialog:getServerInfo()
    local vo=acZglbVoApi:getAcVo()

    if vo.l then
        for k,v in pairs(vo.l) do
            if v[2]==0 then
                -- local idx=self:getIdxBy(v[1])
                local idx = v[1]
                self.sidTb[idx]={ v[4], v[5], v[6], v[7] }
            end
        end
    end
end

function acZglbDialog:getCache()
    local vo=acZglbVoApi:getAcVo()

    -- self:setCache()
    local cacheStr=G_getCache("zglb"..vo.st)
    if cacheStr and cacheStr~="" then
        local objTb=G_Json.decode(cacheStr)
        self.sidTb=objTb
    end
    self:getServerInfo()
end

function acZglbDialog:setCache()
    local vo=acZglbVoApi:getAcVo()
    local setStr=G_Json.encode(self.sidTb)
    G_setCache("zglb"..vo.st, setStr)
end

function acZglbDialog:dispose()
    
end
