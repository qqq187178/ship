acXrqdTab1=commonDialog:new()

function acXrqdTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acXrqdTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.selectTb={}
    self:initTableView()
    return self.bgLayer
end

function acXrqdTab1:initTableView()
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acXrqdBkg0.jpg", ccp(0,20))
    bkg:setScaleX(G_VisibleSizeWidth/bkg:getContentSize().width)
    bkg:setScaleY((G_VisibleSizeHeight-160-20)/bkg:getContentSize().height)

    local titleBkg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-185), "acjtzksd_bkg2.png", {anchorCcp=ccp(0.5,0.5)})
    titleBkg:setScaleY(1.5)

    local vo=acXrqdVoApi:getAcVo()
    local cfg=vo.acCfg

    local rd1=cfg.pool1
    local tlb1=getlocal("ac_xrqd_lab26")

    local rd2=cfg.pool2
    local tlb2=getlocal("ac_xrqd_lab27")

    local titleTb={tlb1, tlb2}
    local rdTb={rd1, rd2}
    G_addGroup_showRewardBtn(self.bgLayer, ccp(80, titleBkg:getPositionY()), titleTb, rdTb, {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum, btnPic="acXrqd_gift.png", btnLb="",scale=1})

    local vo = acXrqdVoApi:getAcVo()
    local cfg = vo.acCfg
    G_addAcTime(self.bgLayer, vo.et-24*3600, vo.et, ccp(titleBkg:getPositionX(),titleBkg:getPositionY()+10), {anchorCcp=ccp(0.5,0.5), type=2})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth-50, titleBkg:getPositionY()), 5, "ac_xrqd_tab1_info", {paramTb={{},{},{},{cfg.rLimit}}})

    local cellH=G_VisibleSizeHeight-220-G_is5x(60,0)
    local len=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(G_VisibleSizeWidth, cellH), callFun, callFun2, cellH, len)
    
end

function acXrqdTab1:tvHandler(cell,idx,cellH)
    local vo=acXrqdVoApi:getAcVo()
    local cfg=vo.acCfg

    local bkg = G_addSp_noPlist(cell, "public/acXrqdBkg.jpg", ccp(G_VisibleSizeWidth*0.5,cellH), {anchorCcp=ccp(0.5,1)})

    local sy = cellH-20
    local rd = FormatItem( {xrqd={{xrqd_a1=1,index=1}}}, true ,true)[1]
    local sp1 = G_addItem(cell, self.layerNum, ccp(100,sy), 65, rd, {isNoBg=true})
    self.lb1 = G_addLb(cell, ccp(sp1:getPositionX()+sp1:getContentSize().width,sp1:getPositionY()), vo.xrqd_a1, 22)

    local rd2 = FormatItem( {xrqd={{xrqd_a2=1,index=1}}}, true ,true)[1]
    local sp2 = G_addItem(cell, self.layerNum, ccp(400,sy), 65, rd2, {isNoBg=true})
    self.lb2 = G_addLb(cell, ccp(sp2:getPositionX()+sp2:getContentSize().width,sp2:getPositionY()), vo.xrqd_a2, 22)

    local function callFun()
        self:updateUI()
    end
    local function clkHandler(a,b,tag)
        if acXrqdVoApi:isShowGift(tag)==false then
            local td = acXrqdShowDialog:new()
            td:init(self.layerNum+1, callFun, tag)
        end
    end
    local bkgH=bkg:getContentSize().height
    local bkg1 = G_addSp_noPlist(bkg, "public/acXrqdBkg1.png", ccp(12,bkgH-48), {anchorCcp=ccp(0,1), layerNum=self.layerNum, callFun=clkHandler, tag=1})
    self:addCard(bkg1, 1)
    local bkg2 = G_addSp_noPlist(bkg, "public/acXrqdBkg2.png", ccp(308,bkgH-48), {anchorCcp=ccp(0,1), layerNum=self.layerNum, callFun=clkHandler, tag=2})
    self:addCard(bkg2, 2)
    local bkg3 = G_addSp_noPlist(bkg, "public/acXrqdBkg3.png", ccp(12,18), {layerNum=self.layerNum, callFun=clkHandler, tag=3})
    self:addCard(bkg3, 3)
    local bkg4 = G_addSp_noPlist(bkg, "public/acXrqdBkg4.png", ccp(308,18), {layerNum=self.layerNum, callFun=clkHandler, tag=4})
    self:addCard(bkg4, 4)
end

function acXrqdTab1:addCard(bkg1, idx)
    local vo=acXrqdVoApi:getAcVo()
    local cfg=vo.acCfg
    local info=vo.rankingList["r"..idx] and vo.rankingList["r"..idx][1] or {}

    local function giftHandler(a,b,tag)
        local rdTb1=cfg.rankList1[idx]
        local rdTb2=cfg.rankList2[idx]
        local rd1=rdTb1[1].r
        local rd2=rdTb1[2].r
        local rd3=rdTb1[3].r
        local rd4=rdTb2.r
        local tlb1=getlocal("ac_xrqd_lab7",{1})
        local tlb2=getlocal("ac_xrqd_lab7",{2})
        local tlb3=getlocal("ac_xrqd_lab7",{3})
        local tlb4=getlocal("ac_xrqd_lab8")
        local titleTb={tlb1, tlb2, tlb3, tlb4}
        local rdTb={rd1, rd2, rd3, rd4}
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 650), nil, nil, titleTb, rdTb)
    end

    local bkgW=bkg1:getContentSize().width
    local bkgH=bkg1:getContentSize().height

    local tsp1 = G_addSp(bkg1, ccp(0,bkgH), "acXrqd_labBkg"..idx..".png", {anchorCcp=ccp(0,1), childNum=3})
    G_addLb(tsp1, ccp(10,tsp1:getContentSize().height*0.5), getlocal("ac_xrqd_lab"..idx), 22)

    local gift1 = G_addSp(bkg1, ccp(bkgW+10,bkgH+10), "acXrqd_gift.png", {anchorCcp=ccp(1,1), layerNum=self.layerNum, callFun=giftHandler, childNum=3})

    local tbkg1 = G_addSp(bkg1, ccp(0,0), "achdwy_descBkg.png", {anchorCcp=ccp(0,0), childNum=2})
    tbkg1:setScaleX(200/tbkg1:getContentSize().width)
    tbkg1:setScaleY(60/tbkg1:getContentSize().height)

    local scoreStr=info[3] or 0
    local lb2 = G_addLb(bkg1, ccp(5,5), getlocal("ac_xrqd_lab6",{scoreStr}), 22, {anchorCcp=ccp(0,0), childNum=3})

    local nameStr=info[4] or getlocal("ac_xrqd_lab14")
    G_addLb(bkg1, ccp(5,lb2:getContentSize().height+5), getlocal("ac_xrqd_lab5",{1,nameStr}), G_getLS(22,16), {anchorCcp=ccp(0,0), childNum=3})

    local function drawHandler(a,b,tag)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.xrqd then
                acXrqdVoApi:updateData(sData.data.xrqd) 

                FormatItem2(sData.data.xrqd.reward, true, true)
                self:updateUI()
            end
        end
        local function findSid()
            local list=vo.rankingList["r"..tag]
            for k,v in pairs(list) do
                if v[2]==playerVoApi:getPlayerAid() then
                    return k
                end
            end
            return 0
        end
        local rankNum=findSid()
        if rankNum>0 then
            socketHelper:xrqd_rankingReward(rankNum,tag,realSwitchSubTab)
        else
            socketHelper:xrqd_comReward(tag,realSwitchSubTab)
        end
    end

    if acXrqdVoApi:isOver()==false and vo.poolscore[idx]<cfg.maxScore then
        G_addScale9Sp(bkg1, ccp(0, 0), "BlackAlphaBg.png", CCRect(10, 10,1,1), CCSizeMake(bkgW,bkgH), {opacity=200})
    end

    if acXrqdVoApi:isShowGift(idx)==true then
        local giftSp = G_addSp(bkg1, ccp(bkgW*0.5,bkgH*0.5+20), "acXrqd_box.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=drawHandler, childNum=2})
        giftSp:setTag(idx)
        G_addLb(bkg1, ccp(bkgW*0.5,bkgH*0.5-35), getlocal("ac_redbagback_lb3",{vo.rlog1[idx],cfg.partnerLimit}), 22, {anchorCcp=ccp(0.5,1), childNum=2})
    end

end

function acXrqdTab1:updateUI()
    local acVo = acXrqdVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acXrqdTab1:dispose()
end





