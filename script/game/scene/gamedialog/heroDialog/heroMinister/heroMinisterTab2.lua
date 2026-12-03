heroMinisterTab2 ={}
function heroMinisterTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function heroMinisterTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.curTabIdx=1
    self.defH=380
    self.tabTb={}
    self:initTableView()
    self.tickNum=999
    self.zkTb={{},{},{}}
    return self.bgLayer
end

function heroMinisterTab2:initTableView()
    local function clkTabFun(a,b,tag)
        print("clkTabFun", self.curTabIdx, tag)
        if tag==self.curTabIdx then
            do return end
        end
        self.tabTb[self.curTabIdx][1]:setOpacity(0)
        self.tabTb[self.curTabIdx][2]:setOpacity(255)
        self.curTabIdx=tag
        self.tabTb[self.curTabIdx][1]:setOpacity(255)
        self.tabTb[self.curTabIdx][2]:setOpacity(0)
        self:updateUI()
    end

    local bottomBkg=G_addSp_noPlist(self.bgLayer, "public/allianceDomain/aD_contentBg.jpg", ccp(G_SW*0.5,G_SH-160), {anchorCcp=ccp(0.5,1)})
    bottomBkg:setScaleY(1.5)

    local sy=G_SH-158
    local btnW=140
    for i=1,3 do
        local opacity1=self.curTabIdx==i and 255 or 0
        local opacity2=self.curTabIdx==i and 0 or 255
        local btnX=110+(i-1)*btnW
        local btn1=G_addSp(self.bgLayer, ccp(btnX,sy), "minister_tabBtn1.png", {layerNum=self.layerNum+1, touchNum=3, callFun=clkTabFun, anchorCcp=ccp(0,0.5), opacity=opacity1, tag=i})
        local btn2=G_addSp(self.bgLayer, ccp(btnX,sy), "minister_tabBtn2.png", {layerNum=self.layerNum+1, touchNum=3, callFun=clkTabFun, anchorCcp=ccp(0,0.5), opacity=opacity2, tag=i})
        local btnLb=G_addWrapLb(self.bgLayer, ccp(btnX+2, sy), getlocal("heroMiniSter_tab2_"..i), G_getLS(20,18), btnW-4, {anchorCcp=ccp(0,0.5), lbType="center"})
        table.insert(self.tabTb, {btn1, btn2})
    end

    self.zkTb={}

    self.tvW=G_SW
    self.tvH=sy-35
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, self.tvLen)
end

function heroMinisterTab2:tvHandler(cell,idx,cellH)
    if self.curTabIdx==1 then
        self:showTab1(cell,idx,cellH)
    elseif self.curTabIdx==2 then
        self:showTab2(cell,idx,cellH)
    elseif self.curTabIdx==3 then
        self:showTab2(cell,idx,cellH)
    end

    local function autoFun()
        local function getDataback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                heroMinisterVoApi:updateData(sData)
                self:updateUI()
                self.tickNum=0
            end
        end
        socketHelper:minister_auto(getDataback)
    end
    self.autoBtn=G_addBtn(cell, self.layerNum+1, ccp(self.tvW*0.5, 15), getlocal("heroMiniSter_lb21"), "ac_common_btn1.png", "ac_common_btn2.png", autoFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
    self.autoBtn:setEnabled(false)
end

function heroMinisterTab2:tick()
    self.tickNum=self.tickNum+1
    self.autoBtn:setEnabled(self.tickNum>10)
end

function heroMinisterTab2:showSetDialog(bid, idx, vo)
    local function callBack( ... )
        if self.curTabIdx==1 then
            self:updateUI()
        else
            local recordPoint=self.tv2:getRecordPoint()
            self.tv2:reloadData()
            self.tv2:recoverToRecordPoint(recordPoint)
        end
    end
    local dataTb={bid=bid, idx=idx, vo=vo, callBack=callBack}
    heroMinisterVoApi:showSetDialog(self.layerNum+1, dataTb)
end

function heroMinisterTab2:addDeleteBtn(bkg, mid)
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)
    local function deleteFun(a,b,tag)
        local function getDataback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                heroMinisterVoApi:updateData(sData)
                if self.curTabIdx==1 then
                    self:updateUI()
                else
                    local recordPoint=self.tv2:getRecordPoint()
                    self.tv2:reloadData()
                    self.tv2:recoverToRecordPoint(recordPoint)
                end
            end
        end
        socketHelper:minister_unset(mid, nil, getDataback)
    end
    G_addBtn(bkg, self.layerNum+1, ccp(bkgW-2, bkgH-2), "", "minister_deleteBtn.png", "minister_deleteBtn.png", deleteFun, {touchNum=5, anchorCcp=ccp(1,1)})
end

function heroMinisterTab2:showTab1(cell,idx,cellH)
    local bid="g1"
    local cfg=ministerCfg.buildingList[bid]
    local buildCfg=buildingCfg[cfg.buildingType[1]]
    local voTb=heroMinisterVoApi:getBuildMinister(bid)
    local buildPic=buildCfg.style
    local buildName=getlocal(cfg.name)

    -- info
    G_addSp(cell, ccp(20, self.tvH-10), buildPic, {anchorCcp=ccp(0,1), scale=0.9})
    G_addLb(cell, ccp(320, self.tvH-30), buildName, G_getLS(22,18), {anchorCcp=ccp(0,0)})

    heroMinisterVoApi:addSX(cell, ccp(320, self.tvH-50), bid, 280)
    -- local function tjFun(a,b,tag)
    --     print(a,b,tag)
    -- end
    -- G_addBtn(cell, self.layerNum+1, ccp(330, self.tvH-250), getlocal("heroMiniSter_lb15"), "minister_btn1.png", "minister_btn2.png", tjFun, {touchNum=5, anchorCcp=ccp(0,0)})

    -- card
    local function clkCardFun(a,b,tag)
        print("clkCardFun")
    end
    local function selectFun(a,b,tag)
        self:showSetDialog(bid, tag)
    end
    local sy=self.tvH-260
    local cardW=180
    local cardH=172
    for i=1,3 do
        local sx=30+(i-1)*cardW+cardW*0.25
        local isLock=heroMinisterVoApi:isLock(bid, i)
        if isLock==true then
            local needLv=cfg.needBuildingLv[i]
            local cardSp=G_addSp(cell, ccp(sx, sy), "minister_bkg_hong.png", {anchorCcp=ccp(0,1)})
            G_addWrapLb(cardSp, ccp(2, 26), getlocal("heroMiniSter_lb16",{needLv}), G_getLS(18,14), G_getW(cardSp)-4, {anchorCcp=ccp(0,0.5), lbType="center"})
            G_addSp(cardSp, ccp(G_getW(cardSp)*0.5, 120), "minister_lock.png", {anchorCcp=ccp(0.5,0.5), scale=1.2})
        elseif voTb[i]==nil then
            local huiSp=G_addSp(cell, ccp(sx, sy), "minister_bkg_hui.png", {layerNum=self.layerNum+1, touchNum=5, callFun=selectFun, anchorCcp=ccp(0,1), tag=i})
            G_addSp(huiSp, ccp(G_getW(huiSp)*0.5, 120), "minister_plus2.png", {anchorCcp=ccp(0.5,0.5), scale=1.5})
            G_addWrapLb(huiSp, ccp(2, 26), getlocal("heroMiniSter_lb26"), G_getLS(18,16), G_getW(huiSp)-4, {anchorCcp=ccp(0,0.5), lbType="center"})
        else 
            local cardSp=heroMinisterVoApi:getCard(cell, ccp(sx, sy), voTb[i], self.layerNum+1, clkCardFun, i)
            self:addDeleteBtn(cardSp, voTb[i].mid)
            local function changeFun()
                self:showSetDialog(bid, i, voTb[i])
            end
            G_addBtn(cell, self.layerNum+1, ccp(sx+12, sy-cardH-2), getlocal("heroMiniSter_lb27"), "ac_common_btn7.png", "ac_common_btn8.png", changeFun, {touchNum=5, anchorCcp=ccp(0,1)})
        end
    end

    -- shuxing
    self.sxTb=heroMinisterVoApi:getBuildEffStr2(bid)
    sy=sy-cardH-100
    local tvH=sy-100
    local sxBkg=G_addScale9Sp(cell, ccp(10, sy+35), "minister_tab2_bkg.png", CCRect(50,50,1,1), CCSizeMake(self.tvW-20, tvH), {anchorCcp=ccp(0,1)} )
    G_addSp(sxBkg, ccp(G_getW(sxBkg)*0.5, G_getH(sxBkg)), "minister_tab2_bkg2.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(sxBkg, ccp(G_getW(sxBkg)*0.5, G_getH(sxBkg)-5), getlocal("heroMiniSter_lb46"), G_getLS(22,18), {anchorCcp=ccp(0.5, 1)})
    local len=#self.sxTb
    self.tvH2=G_getLS(30, 50)
    local function callFun11(cell2,idx2,cellH2)
        self:tvHandler2(cell2,idx2,cellH2)
    end
    local function callFun22(isMoved)
        self.isMoved = isMoved
    end
    G_addTv(sxBkg, ccp(0,2), self.layerNum+1, CCSizeMake(self.tvW, tvH-35), callFun11, callFun22, self.tvH2, len)

    if len<1 then
        G_addWrapLb(sxBkg, ccp(20, G_getH(sxBkg)*0.5), getlocal("heroMiniSter_lb64"), G_getLS(22,18), G_getW(sxBkg)-40, {anchorCcp=ccp(0,0.5), lbType="center"})
    end

    -- btn
    G_addWrapLb(cell, ccp(self.tvW*0.5, 100), getlocal("heroMiniSter_lb22"), G_getLS(20,18), self.tvW-20, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=ccc3(249,78,65)})
end

function heroMinisterTab2:tvHandler2(cell,idx,cellH)
    local info=self.sxTb[idx+1]
    -- local nameLb=G_addLb(cell, ccp(118, cellH*0.5), info.str, G_getLS(20,16), {anchorCcp=ccp(1,0.5), fColor=G_ColorYellow})
    local descLb=G_addWrapLb(cell, ccp(10, cellH*0.5), info.desc, G_getLS(20,16), self.tvW-20, {anchorCcp=ccp(0,0.5), lbType="center"})
end

function heroMinisterTab2:showTab2(cell,idx,cellH)
    local totalH=self:getTv22H()
    local function callFun(cell,idx,cellH)
        self:tvHandler22(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv2=G_addTv(cell, ccp(0,90), self.layerNum, CCSizeMake(self.tvW, self.tvH-90), callFun, callFun2, totalH, 1)
end

function heroMinisterTab2:getTv22H(idx)
    self.tab2DataTb=heroMinisterVoApi:getBuildCfgByType(self.curTabIdx)

    local function getStrH(bid)
        local sxTb=heroMinisterVoApi:getBuildEffStr2(bid)

        local totalH=0
        for k,v in pairs(sxTb) do
            local wLb = GetTTFLabelWrap(v.desc, G_getLS(20,16), CCSizeMake(290,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            totalH=totalH+G_getH(wLb)
        end

        return totalH
    end

    local hTb={}
    local totalH=0
    local len=math.ceil(#self.tab2DataTb/2)
    for i=1,len do
        local cfg1=self.tab2DataTb[(i-1)*2+1]
        local cfg2=self.tab2DataTb[(i-1)*2+2]
        local h1=getStrH(cfg1.bid)
        local h2=cfg2 and getStrH(cfg2.bid) or 0

        if self.zkTb[self.curTabIdx][i]==true then
            hTb[i]=math.max(430+math.max(h1, h2), 500)
        else
            if h1==0 and h2==0 then
                hTb[i]=self.defH
            else
                hTb[i]=500
            end
        end
        totalH=totalH+hTb[i]
    end

    if idx then
        return hTb[idx] or 500
    else
        return totalH+20
    end
end

function heroMinisterTab2:tvHandler22(cell,idx,cellH)
    local sy=cellH-5
    local btnW=(G_SW-10)/2
    local len=math.ceil(#self.tab2DataTb/2)
    for i=1,len do
        local needH=self:getTv22H(i)
        for j=1,2 do
            local bCfg=self.tab2DataTb[(i-1)*2+j]
            if bCfg then
                local sx=10+(j-1)*btnW
                local cardSp=self:getCard(cell, ccp(sx,sy), bCfg, needH, i)
            end
        end
        sy=sy-needH-2
    end
end

function heroMinisterTab2:getCard(cell, pos, bCfg, bkgH, ixs)
    local cfg=ministerCfg.buildingList[bCfg.bid]
    local buildCfg=buildingCfg[cfg.buildingType[1]]
    local voTb=heroMinisterVoApi:getBuildMinister(bCfg.bid)
    local buildPic=buildCfg.style
    local buildName=getlocal(cfg.name)

    local bkgSp=G_addScale9Sp(cell, pos, "minister_img1.png", CCRect(20,20,1,1), CCSizeMake(300, bkgH), {anchorCcp=ccp(0,1)} )
    local bkgW=G_getW(bkgSp)
    local bkgH=G_getH(bkgSp)
    local buildSp=G_addSp(bkgSp, ccp(5, bkgH-10), buildPic, {anchorCcp=ccp(0,1)})
    local scale=150/math.max(G_getW(buildSp), G_getH(buildSp))
    if bCfg.bid=="g11" then
        buildSp:setScale(scale*0.7)
    elseif bCfg.bid=="g15" then
        buildSp:setScale(scale*0.8)
    else
        buildSp:setScale(scale)
    end
    local lb=G_addWrapLb(bkgSp, ccp(130, bkgH-5), buildName, G_getLS(20,16), bkgW-130, {anchorCcp=ccp(0,1)})
    heroMinisterVoApi:addSX(bkgSp, ccp(130, bkgH-G_getH(lb)-25), bCfg.bid, bkgW-130)

    local function clkCardFun(a,b,tag)
        print("clkCardFun", pos.y, bkgH, ixs)
    end
    local function selectFun(a,b,tag)
        self:showSetDialog(bCfg.bid, tag)
    end
    local sy=bkgH-136
    local cardW=150
    local cardH=172
    local len=#cfg.needBuildingLv

    for i=1,len do
        local sx=len==1 and bkgW*0.5-71 or 6+(i-1)*(cardW-3)
        local needLv=cfg.needBuildingLv[i]
        local isLock=heroMinisterVoApi:isLock(bCfg.bid, i)
        if isLock==true then
            local cardSp=G_addSp(bkgSp, ccp(sx, sy), "minister_bkg_hong.png", {anchorCcp=ccp(0,1)})
            G_addWrapLb(cardSp, ccp(2, 26), getlocal("heroMiniSter_lb16",{needLv}), G_getLS(18,14), G_getW(cardSp)-4, {anchorCcp=ccp(0,0.5), lbType="center"})
            G_addSp(cardSp, ccp(G_getW(cardSp)*0.5, 120), "minister_lock.png", {anchorCcp=ccp(0.5,0.5), scale=1.2})
        elseif voTb[i]==nil then
            local huiSp=G_addSp(bkgSp, ccp(sx, sy), "minister_bkg_hui.png", {layerNum=self.layerNum, touchNum=2, callFun=selectFun, anchorCcp=ccp(0,1), tag=i})
            G_addSp(huiSp, ccp(G_getW(huiSp)*0.5, 120), "minister_plus2.png", {anchorCcp=ccp(0.5,0.5), scale=1.5})
            G_addWrapLb(huiSp, ccp(2, 26), getlocal("heroMiniSter_lb26"), G_getLS(18,16), G_getW(huiSp)-4, {anchorCcp=ccp(0,0.5), lbType="center"})
        else 
            local cardSp=heroMinisterVoApi:getCard(bkgSp, ccp(sx, sy), voTb[i], self.layerNum, clkCardFun, i)
            self:addDeleteBtn(cardSp, voTb[i].mid)
            local function changeFun()
                self:showSetDialog(bCfg.bid, i, voTb[i])
            end
            G_addBtn(bkgSp, self.layerNum+1, ccp(sx+12, sy-cardH-2), getlocal("heroMiniSter_lb27"), "ac_common_btn7.png", "ac_common_btn8.png", changeFun, {touchNum=2, anchorCcp=ccp(0,1)})
        end
    end

    if bkgH==self.defH then
        return cell
    end

    -- shu xing
    local tvH=bkgH-self.defH-20
    local function callFun111(cell2,idx2,cellH2)
        local sxTb=heroMinisterVoApi:getBuildEffStr2(bCfg.bid)
        local sy = cellH2

        for k,v in pairs(sxTb) do
            -- local nameLb=G_addLb(cell, ccp(0, sy), v.str, G_getLS(20,16), {anchorCcp=ccp(0,1), fColor=G_ColorYellow})
            -- sy=sy-G_getH(nameLb)-2

            local descLb=G_addWrapLb(cell2, ccp(5, sy), v.desc, G_getLS(20,16), 290, {anchorCcp=ccp(0,1)})
            sy=sy-G_getH(descLb)-5
        end
    end
    local function callFun222(isMoved)
        self.isMoved = isMoved
    end
    G_addTv(cell, ccp(pos.x+6, pos.y-G_getH(bkgSp)+35), nil, CCSizeMake(bkgW-12, tvH), callFun111, callFun222, tvH, 1)

    local function changeFun()
        self.zkTb[self.curTabIdx][ixs]=not self.zkTb[self.curTabIdx][ixs]
        
        local recordPoint=self.tv2:getRecordPoint()
        self.tv2:reloadData()
        self.tv2:recoverToRecordPoint(recordPoint)
    end

    local btnStr=getlocal("heroMiniSter_lb28")
    local btnPic="minister_btn9.png"
    if self.zkTb[self.curTabIdx][ixs]==true then
        btnPic="minister_btn10.png"
        btnStr=getlocal("heroMiniSter_lb29")
    end
    G_addBtn(bkgSp, self.layerNum+1, ccp(bkgW*0.5, 2), btnStr, btnPic, btnPic, changeFun, {touchNum=5, anchorCcp=ccp(0.5,0)})

    return cell
end

function heroMinisterTab2:initCard(cardSp, vo)
    local cardW=G_getW(cardSp)
    local cardH=G_getH(cardSp)

    local nameLb=G_addWrapLb(cardSp, ccp(2, 30), vo.name, G_getLS(20,16), cardW-4, {anchorCcp=ccp(0,0.5), lbType="center"})
    local lvLb=G_addLb(cardSp, ccp(cardW*0.5, 2), G_LV()..vo.lv, 20, {anchorCcp=ccp(0.5,0)})

    -- star
    for i=1,vo.maxNum do
        local sx=10+(i-1)*20
        local scale=0.6
        if i<=vo.starNum then
            G_addSp(cardSp, ccp(sx,50), "StarIcon.png", {anchorCcp=ccp(0.5,0.5), scale=scale})
        else
            G_addSp(cardSp, ccp(sx,50), "starIconEmpty.png", {anchorCcp=ccp(0.5,0.5), scale=scale})
        end
    end
end

function heroMinisterTab2:updateUI()
    if self and self.tv then
        self.tv:reloadData()
    end
end

function heroMinisterTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
