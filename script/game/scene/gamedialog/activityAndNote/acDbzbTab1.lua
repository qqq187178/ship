acDbzbTab1={}

function acDbzbTab1:new(gotoFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    self.layerNum=nil
    self.gotoFun=gotoFun

    return nc
end

function acDbzbTab1:dispose()
    self=nil
end

function acDbzbTab1:init(layerNum)
    self.layerNum=layerNum
    self.bgLayer=CCLayer:create()

    local vo=acDbzbVoApi:getAcVo()
    self.verStr = ""
    if vo and vo.appear >= 2 then
        self.verStr = "_v"..vo.appear
    end

    self:initUI()

    return self.bgLayer
end

function acDbzbTab1:initUI()
    local vo=acDbzbVoApi:getAcVo()
    local cfg=acDbzbVoApi:getAcCfg()
    local rankProp = FormatItem(acDbzbVoApi:getAcCfg("rankProp"))[1]
    local upgradeProp = FormatItem(acDbzbVoApi:getAcCfg("lvProp"))[1]
    local exchangeGetProp = FormatItem(acDbzbVoApi:getAcCfg("exchangeGetProp"))[1]
    local drawProp = FormatItem(acDbzbVoApi:getAcCfg("drawProp"))[1]
    if self.panel then
        self.panel:stopAllActions()
        self.panel:removeFromParentAndCleanup(true)
        self.panel=nil
    end
    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0,0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition(0, 0)
    self.bgLayer:addChild(self.panel)
    G_addSp_noPlist(self.panel, "public/acdbzb/acDbzbBkg"..self.verStr..".jpg", ccp(0, G_SH-80), {anchorCcp=ccp(0, 1), childNum=1})

    local vo=acDbzbVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et-3600*24)
    G_addLb(self.panel,ccp(G_SW*0.5,G_SH-170),timeStr,20,{anchorCcp=ccp(0.5,0.5)})

    local paramTb={{drawProp.name},{},{cfg.rankLimit, rankProp.name},{upgradeProp.name},{upgradeProp.name, exchangeGetProp.name}}
    G_addInfoBtn(self.panel, self.layerNum, ccp(G_SW-40, G_SH-180), 6, "ac_dbzb_info",{anchorCcp=ccp(0.5,0.5), paramTb=paramTb})

    self:initCell()
    self:initMid()
    self:initBottom()
end

function acDbzbTab1:initCell(px, py)
    local vo=acDbzbVoApi:getAcVo()
    local cfg=acDbzbVoApi:getAcCfg()
    self.allCellPosTb={}
    local cellBkg=G_addScale9Sp(self.panel, ccp(0, G_SH-230), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 600), {anchorCcp=ccp(0,1), opacity=0} )
    self.cellBkg=cellBkg
    local function addItem(idx, px, py)
        self.allCellPosTb[idx]=ccp(px,py)
        local floorNum=vo.location[1]
        local cfg=acDbzbVoApi:getAcCfg("cellRList")[floorNum][idx]
        
        local icon
        if cfg.r then
            G_addSp(cellBkg, ccp(px, py), "ac_dbzb_itemBkg3.png", {anchorCcp=ccp(0.5,0.5), scale=1})
            local rd=FormatItem(cfg.r)[1]
            if cfg.lvAddR then
                rd.num=rd.num+cfg.lvAddR*vo.level
            elseif cfg.starAddR then
                rd.num=rd.num+(cfg.starAddR[vo.star] or 0)
            end
            icon=G_addItem(cellBkg, self.layerNum, ccp(px, py), 70, rd, {anchorCcp=ccp(0.5,0.5), touchNum=3, isShowNum=true, isNoBg=true, showFdj=true})
        else
            if cfg.rType==2 or cfg.rType==3 then
                G_addSp(cellBkg, ccp(px, py), "ac_dbzb_itemBkg1.png", {anchorCcp=ccp(0.5,0.5), scale=1})
            elseif cfg.rType==4 or cfg.rType==5 then
                G_addSp(cellBkg, ccp(px, py), "ac_dbzb_itemBkg2.png", {anchorCcp=ccp(0.5,0.5), scale=1})
            end
            icon=G_addSp(cellBkg, ccp(px, py), "ac_dbzb_itemImg"..cfg.rType..".png", {anchorCcp=ccp(0.5,0.5), scale=1})
        end
        -- G_addLb(icon,G_getC(icon),idx,28,{anchorCcp=ccp(0.5,0.5)})
    end
    
    local sx=85
    local sz=65
    local space=82
    local hspace=space
    local backH=G_getH(cellBkg)-35
    for i=1,6 do
        local px=sx+sz/2+((i-1)%6)*space
        addItem(i, px, backH)
        addItem(17-i, px, backH-hspace*5)
    end
    for j=1,4 do
        local px1=sz*0.5+sx
        local px2=sz*0.5+sx+5*space
        addItem(21-j, px1, backH-hspace*j)
        addItem(j+6, px2, backH-hspace*j)
    end

    local curSelectIdx=vo.location[2]
    local curPos=self.allCellPosTb[curSelectIdx]
    self.selectSp=G_addSp(cellBkg, curPos, "ac_dbzb_select.png", {anchorCcp=ccp(0.5,0.5), scale=1})
end

function acDbzbTab1:initMid()
    local vo=acDbzbVoApi:getAcVo()
    local cfg=acDbzbVoApi:getAcCfg()

    local cellBkg=G_addScale9Sp(self.panel, ccp(120, G_SH-230-80), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(400, 400), {anchorCcp=ccp(0,1), opacity=0} )
    local bw=G_getW(cellBkg)
    local bh=G_getH(cellBkg)
    local function useItemFun(a,b,tag)
        print(a,b,tag)
        
        local function useFun()
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    self.showData=sData.data.dbzb
                    self:startEff(tag+1==2 and 1 or (tag+1==3 and 3 or 5), true)
                    -- acDbzbVoApi:updateData(sData.data.dbzb)
                    -- FormatItem2(sData.data.dbzb.reward, true, true)
                    -- self:initUI()
                end
            end

            socketHelper:dbzb_useProp("p"..(tag+1), callback)
        end

        local function buyFun()
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    local costGem=cfg.propCost[tag]
                    playerVoApi:setGems(playerVoApi:getGems()-costGem)
                    useFun()
                end
            end

            socketHelper:dbzb_buyProp(1, "p"..(tag+1), callback)
        end

        local function buyHandler(pid)
            local costGem=cfg.propCost[tag]
            G_checkGem(costGem,getlocal("aiTroops_lb79",{costGem}),self.layerNum+1,buyFun)
        end

        local curPro=vo.progress[tag]
        local maxPro=cfg.needProgress[tag]
        local pro=1-math.min(1, curPro/maxPro)
        local rdTb=FormatItem(cfg.buyProp, true, true)

        local ownPNum = vo[rdTb[tag].key] or 0

        if pro==0 or ownPNum > 0 then
            useFun()
        else
            buyHandler()
        end
    end
    local iconW=73
    local sy=bh-20
    self.szMaskTb={{}, {}, {}}
    local rdTb=FormatItem(cfg.buyProp, true, true)
    for i=1,3 do
        local curPro=vo.progress[i]
        local maxPro=cfg.needProgress[i]
        local sx=i*100
        local iconSp
        local rd=rdTb[i]
        local ownPNum = vo[rdTb[i].key] or 0

        if curPro<maxPro and ownPNum<=0 then
            iconSp=G_addItem(cellBkg, self.layerNum, ccp(sx, sy), iconW, rd, {anchorCcp=ccp(0.5,1), touchNum=3, isNoBg=true})
            -- iconSp:setScale(0.9)
        else
            iconSp=G_addSp(cellBkg, ccp(sx, sy), rd.pic, {anchorCcp=ccp(0.5,1), layerNum=self.layerNum, touchNum=3, callFun=useItemFun, tag=i, scale=1})
        end

        -- 添加遮罩层
        local clipper=CCClippingNode:create()
        clipper:setContentSize(CCSizeMake(iconW,iconW))
        clipper:setAnchorPoint(ccp(0.5,1))
        clipper:setPosition(sx, sy)

        G_addSp(clipper, ccp(0,-1), "ac_dbzb_sz_pro.png", {anchorCcp=ccp(0,0)})

        local stencil=CCDrawNode:getAPolygon(CCSizeMake(iconW,iconW),1,1)
        clipper:setStencil(stencil) --遮罩
        cellBkg:addChild(clipper,999)

        local btn=G_addSp(iconSp, ccp(G_getW(iconSp)*0.5, -5), "ac_dbzb_szBtn.png", {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=useItemFun, tag=i})
        local goldSP=G_addSp(btn, ccp(G_getW(btn)*0.5-5, G_getH(btn)*0.5), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=1})
        local goldLb=G_addLb(btn, ccp(G_getW(btn)*0.5-5, G_getH(btn)*0.5), cfg.propCost[i], 20, {anchorCcp=ccp(0,0.5), childNum=2})
        
        local pro=1-math.min(1, curPro/maxPro)
        if ownPNum > 0 then
            pro = 0
        end
        local stencil=CCDrawNode:getAPolygon(CCSizeMake(iconW,iconW),pro,pro)
        clipper:setStencil(stencil) --遮罩
        -- maskSp:setScaleY(pro)
        btn:setVisible(pro>0)
        goldSP:setVisible(pro>0)
        goldLb:setVisible(pro>0)
        if pro<=0 then
            G_addSp(cellBkg, ccp(sx, sy-G_getH(iconSp)*0.5), "ac_dbzb_select_sz.png", {anchorCcp=ccp(0.5,0.5), scale=0.95})
        end
    end
    -- 第几层
    sy=sy-180
    G_addSp(cellBkg, ccp(bw*0.5, sy), "ac_dbzb_lbBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    G_addLb(cellBkg,ccp(bw*0.5, sy),getlocal("ac_dbzb_chapterNum",{vo.location[1]}),25,{anchorCcp=ccp(0.5,0.5)})

    local function showGoToPanel(a,b,tag)
        -- 获取途径
        local pid = "p"..tag
        local wayTb = acDbzbVoApi:getAcCfg().propList[pid].getActiveId
        local params = {closeCallBack = nil,layerNum = self.layerNum+1, titleStr = getlocal("tactical_getWay"), width = 540, height = 730, gotoFun=self.gotoFun, dataTb={acType="dbzb", wayTb=wayTb, noTouch=true}}
        G_acPropGetWaySD(params)
    end
    -- 消耗道具
    local sx=90
    sy=sy-122+30
    G_addScale9Sp(cellBkg, ccp(sx-20, sy), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(120, 40), {anchorCcp=ccp(0,0.5)} )
    
    -- 抽奖道具拥有数量
    local rd_draw = FormatItem(acDbzbVoApi:getAcCfg("drawProp"))[1]
    rd_draw.num = vo.p1
    G_addItem(cellBkg, self.layerNum, ccp(sx, sy), 50, rd_draw, {anchorCcp=ccp(1,0.5), touchNum=2, isNoBg=true, childNum=1})
    local lb=G_addLb(cellBkg, ccp(sx, sy), vo.p1, 20, {anchorCcp=ccp(0,0.5), childNum=2})

    G_addSp(cellBkg, ccp(sx+70, sy), "newUI_plus1.png", {anchorCcp=ccp(0,0.5), scale=0.6, layerNum=self.layerNum+1, touchNum=2, callFun=showGoToPanel, tag=1})
    
    sx=sx+160
    G_addScale9Sp(cellBkg, ccp(sx-20, sy), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(120, 40), {anchorCcp=ccp(0,0.5)} )

    -- 升级道具拥有数量
    local rd = FormatItem(acDbzbVoApi:getAcCfg("lvProp"))[1]
    rd.num = vo.p6
    G_addItem(cellBkg, self.layerNum, ccp(sx, sy), 50, rd, {anchorCcp=ccp(1,0.5), touchNum=2, isNoBg=true, childNum=1})
    local lb=G_addLb(cellBkg, ccp(sx, sy), vo.p6, 20, {anchorCcp=ccp(0,0.5), childNum=2})

    G_addSp(cellBkg, ccp(sx+70, sy), "newUI_plus1.png", {anchorCcp=ccp(0,0.5), scale=0.6, layerNum=self.layerNum+1, touchNum=3, callFun=showGoToPanel, tag=6})

    local function logFun()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then

                local log = sData.data.dbzb.report
                if log==nil then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                    do return end
                end

                local record={}
                for k,v in pairs(log) do
                    local reward={}
                    if v[2] then
                        reward = FormatItem(v[2])
                    end
                 
                    table.insert(record,{award=reward,time=v[1],desc=getlocal("ac_dbzb_reward_log_tips")})
                end
                local function sortFunc(a,b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time)>tonumber(b.time)
                    end
                end
                table.sort(record,sortFunc)
                local recordCount=SizeOfTable(record)
                if recordCount==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("ac_Gqlh_log"),record,false,self.layerNum+1,confirmHandler,true,10)
            end
        end
        socketHelper:dbzb_report(callback)
    end
    G_addSp(self.panel, ccp(40,G_SH-760), "ac_common_img2.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, callFun=logFun, scale=1.2})
    -- G_addLb(cellBkg, ccp(bw*0.2,50), getlocal("ac_flzb_lb2"), G_getLS(22,16), {anchorCcp=ccp(0.5,1)})

    -- local lbTb={getlocal("ac_dbzb_btn_zhuan",{1}), getlocal("ac_dbzb_btn_zhuan",{cfg.mul})}
    -- G_addHistoryBtn2(13,cellBkg,self.layerNum,bw*0.2,72,lbTb,"ac_common_img2.png","",true)

    local function rankCallback()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local td = acDbzbRankDialog:new()
                local dataTb={rank=sData.data.ranklist, selfrank=sData.data.selfrank, selfscore=sData.data.selfscore}
                local params = {width = 600, height = 680, layerNum = self.layerNum+1, parent = self, titleStr = getlocal("mainRank"), dataTb=dataTb, noTouch=true}
                td:init(params)
            end
        end
        socketHelper:dbzb_ranklist(callback)
    end
    G_addSp(self.panel, ccp(G_SW-40,G_SH-760), "ac_dbzb_rankBtn.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, callFun=rankCallback, scale=1.2})
    -- G_addLb(cellBkg, ccp(bw*0.8,50), getlocal("mainRank"), G_getLS(22,16), {anchorCcp=ccp(0.5,1)})
end

function acDbzbTab1:initBottom()
    local vo=acDbzbVoApi:getAcVo()
    local cfg=acDbzbVoApi:getAcCfg()

    local function showGoToPanel()
        local pid = "p1"
        local wayTb = acDbzbVoApi:getAcCfg().propList[pid].getActiveId
        local params = {closeCallBack = nil,layerNum = self.layerNum+1, titleStr = getlocal("tactical_getWay"), width = 570, height = 730, gotoFun=self.gotoFun, dataTb={acType="dbzb", wayTb=wayTb, noTouch=true}}
        G_acPropGetWaySD(params)
    end

    local function recruitHandler(a,b,tag)
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if tag>1 then
                    acDbzbVoApi:updateData(sData.data.dbzb)
                    FormatItem2(sData.data.dbzb.reward, true, true)
                    self:initUI()
                else
                    local preNum=vo.location[2]
                    self.showData=sData.data.dbzb
                    local goNum=self.showData.location[2]-preNum
                    if goNum<0 then
                        goNum=20+goNum
                    end
                    self:startEff(goNum)
                end

                G_dadian2("ac_dbzb_lottery", tag)
            end
        end

        if acDbzbVoApi:isOver()==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),30)
        elseif vo.p1<tag then
            showGoToPanel(nil,nil,1)
        else
            socketHelper:dbzb_lottery(tag, callback)
        end
    end

    local btn=G_addSp(self.panel, ccp(G_SW*0.25,G_SH-790), "ac_dbzb_leftBtn"..self.verStr..".png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=recruitHandler, tag=1})
    G_addLb(btn, ccp(G_getW(btn)*0.5, G_getH(btn)*0.5+8), getlocal("ac_dbzb_btn_zhuan",{1}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    G_addSp(btn, ccp(G_getW(btn)*0.5+5, G_getH(btn)+12), "ac_dbzb_p1.png", {anchorCcp=ccp(1,0.5), scale=0.35})
    G_addLb(btn, ccp(G_getW(btn)*0.5+10, G_getH(btn)+12), 1, 22, {anchorCcp=ccp(0,0.5), fColor=vo.p1<1 and G_ColorRed})

    local btn=G_addSp(self.panel, ccp(G_SW*0.75,G_SH-790), "ac_dbzb_rightBtn"..self.verStr..".png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=recruitHandler, tag=10})
    G_addLb(btn, ccp(G_getW(btn)*0.5, G_getH(btn)*0.5+8), getlocal("ac_dbzb_btn_zhuan",{cfg.mul}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    G_addSp(btn, ccp(G_getW(btn)*0.5-10, G_getH(btn)+12), "ac_dbzb_p1.png", {anchorCcp=ccp(1,0.5), scale=0.35})
    G_addLb(btn, ccp(G_getW(btn)*0.5-5, G_getH(btn)+12), cfg.mul, 22, {anchorCcp=ccp(0,0.5), fColor=vo.p1<cfg.mul and G_ColorRed})


    -- 
    local curLevel=vo.level%10
    local maxStar=#cfg.lvList
    local curStar=math.min(maxStar, vo.star+1)
    local costNum=cfg.lvList[curStar][curLevel+1]
    local maxNum=cfg.lvList[maxStar][#cfg.lvList[maxStar]]
    local maxLevel=#cfg.lvList[curStar]
    local isMax=vo.level>=50
    local canLevel=0
    local canNum=0

    if isMax then
        canLevel=-1
        canNum=costNum
    else
        local curNum=0
        for i=curLevel+1,maxLevel do
            curNum=curNum+cfg.lvList[curStar][i]
            if vo.p6>curNum then
                canNum=curNum
                canLevel=canLevel+1
            elseif canNum==0 then
                canNum=curNum
            end
        end
    end
    
    local sx=360
    local sy=G_SH-855
    for i=1,maxStar do
        if i<=vo.star then
            G_addSp(self.panel, ccp(sx, sy), "ac_dbzb_start.png", {anchorCcp=ccp(0.5,0.5)})
        else
            local graySp=GraySprite:createWithSpriteFrameName("ac_dbzb_start.png")
            graySp:setAnchorPoint(ccp(0.5,0.5))
            graySp:setPosition(ccp(sx, sy))
            self.panel:addChild(graySp,1)
        end
        sx=sx+30
    end
    AddProgramTimer(self.panel, ccp(G_SW*0.5, G_SH-880), 101, 102, "", "ac_dbzb_proBkg.png", "ac_dbzb_pro.png", 103)
    local timerSprite = tolua.cast(self.panel:getChildByTag(101), "CCProgressTimer")
    local proSp=G_addSp(self.panel, ccp(G_SW*0.5-203, G_SH-880), "ac_dbzb_pro2.png", {anchorCcp=ccp(0,0.5), childNum=20})
    proSp:setScaleX(isMax and 1 or curLevel/maxLevel)
    if canLevel>0 then
        timerSprite:setPercentage((curLevel+canLevel)/maxLevel*100)
    else
        timerSprite:setPercentage(0)
    end

    G_addSp(self.panel, ccp(525, G_SH-875), "ac_dbzb_start.png", {anchorCcp=ccp(0.5,0.5), scale=1.2, childNum=55})
    G_addLb(self.panel, ccp(120, G_SH-870), G_LV()..vo.level, 22, {anchorCcp=ccp(0,0)})
    G_addLb(self.panel, ccp(560, G_SH-880), canLevel==-1 and getlocal("tactical_lvToMax") or (canLevel>0 and "+"..canLevel or ""), 20, {anchorCcp=ccp(0,0.5), childNum=10})

    if isMax==true then
        local getItem=FormatItem(cfg.exchangeGetProp)[1]
        local costNum=cfg.exchangeNeedProp.dbzb[1].p6
        local dhNum=math.floor(vo.p6/costNum)
        local dhNum_min=math.max(dhNum, 1)

        local function dhFun()
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    acDbzbVoApi:updateData(sData.data.dbzb)
                    FormatItem2(sData.data.dbzb.reward, true, true)
                    self:initUI()
                end
            end
            if dhNum>0 then
                socketHelper:dbzb_exchange(callback)
            else
                showGoToPanel(nil,nil,6)
            end
        end
        local btn=G_addSp(self.panel, ccp(G_SW*0.5,G_SH-940), "newUI_btn8.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=3, callFun=dhFun, scale=0.7})
        G_addLb(btn, G_getC(btn), getlocal("code_gift"), G_getLS(25,22), {anchorCcp=ccp(0.5,0.5)})

        G_addSp(btn, ccp(G_getW(btn)*0.5, G_getH(btn)+15), "ac_dbzb_dh.png", {anchorCcp=ccp(0.5,0.5)})
        local leftLb=G_addLb(btn, ccp(G_getW(btn)*0.5-25, G_getH(btn)+15), costNum*dhNum_min, 28, {anchorCcp=ccp(1,0.5), fColor=dhNum<1 and G_ColorRed})
        
        local rd = FormatItem(acDbzbVoApi:getAcCfg("lvProp"))[1]
        rd.num = vo.p6
        G_addItem(btn, self.layerNum, ccp(G_getW(btn)*0.5-30-G_getW(leftLb)-5, G_getH(btn)+15), 50, rd, {anchorCcp=ccp(1,0.5), touchNum=2, isNoBg=true, childNum=1})

        local rightSp=G_addSp(btn, ccp(G_getW(btn)*0.5+25, G_getH(btn)+15), getItem.pic, {anchorCcp=ccp(0,0.5), scale=0.4})
        G_addLb(btn, ccp(G_getW(btn)*0.5+80, G_getH(btn)+15), "x"..dhNum_min, 28, {anchorCcp=ccp(0,0.5)})

        G_addOneEff(self.panel, ccp(G_SW*0.5, G_SH-880), 10, "ac_dbzb_proEff", {delay = 0.1, childNum=5,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        do return end
    end

    local function clkFun()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local oldStar=vo.star
                acDbzbVoApi:updateData(sData.data.dbzb)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_upgrade_success"),30)
                self:initUI()
                if oldStar~=vo.star then
                    self:addEff2(2)
                else
                    self:addEff2(1)
                end
            end
        end
        if vo.p6>=costNum then
            socketHelper:dbzb_levelup(callback)
        else
            local pCfg = {dbzb={p6=1}}
            local pName = FormatItem(pCfg)[1].name
            G_showTipsDialog(getlocal("ac_gpsj_lb8", {pName}))
        end
    end
    local btn=G_addSp(self.panel, ccp(G_SW*0.5,G_SH-940), "newUI_btn8.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=3, callFun=clkFun, scale=0.7})
    G_addLb(btn, G_getC(btn), getlocal("upgradeBuild"), G_getLS(25,22), {anchorCcp=ccp(0.5,0.5)})
    -- 升级道具拥有数量
    local rd = FormatItem(acDbzbVoApi:getAcCfg("lvProp"))[1]
    rd.num = canNum
    G_addItem(btn, self.layerNum, ccp(G_getW(btn)*0.5-10, G_getH(btn)+15), 50, rd, {anchorCcp=ccp(1,0.5), touchNum=2, isNoBg=true})
    G_addLb(btn, ccp(G_getW(btn)*0.5-5, G_getH(btn)+15), canNum, 28, {anchorCcp=ccp(0,0.5), fColor=vo.p6<canNum and G_ColorRed})
end

function acDbzbTab1:startEff(resultNum, isGo)
    local function stopFun()
        self:stopEff()
    end
    self.effMaskSp=G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=100, layerNum=self.layerNum+1, callFun=stopFun, touchNum=22} )

    self.diceSp=G_addSp(self.effMaskSp, G_getC(self.effMaskSp), "ac_xytz_dice1.png", {anchorCcp=ccp(0.5,0.5), scale=1})

    local function diceEndFunction()
        self.diceSp:removeFromParentAndCleanup(true)
        self.diceSp=G_addSp(self.effMaskSp, G_getC(self.effMaskSp), "ac_xytz_dice"..resultNum..".png", {anchorCcp=ccp(0.5,0.5), scale=1})

        local function callFun()
            if self.diceSp then
                self.diceSp:stopAllActions()
                self.diceSp:removeFromParentAndCleanup(true)
                self.diceSp = nil
            end
            self.effMaskSp:setOpacity(0)
            self:showGotoEff(resultNum)
        end
        E_dealyFun(self.diceSp, isGo and 0.6 or 0.2, callFun)
    end

    if isGo then
        diceEndFunction()
        do return end
    end

    local pzArr1=CCArray:create()
    for kk=1,10 do
        local nameStr="ac_xytz_dicePlay_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr1:addObject(frame)
    end
    local animation1=CCAnimation:createWithSpriteFrames(pzArr1)
    animation1:setDelayPerUnit(0.1)
    local actionArr1 = CCArray:create()
    actionArr1:addObject(CCAnimate:create(animation1))
    actionArr1:addObject(CCCallFunc:create(diceEndFunction))
    local dice1Seq=CCSequence:create(actionArr1)
    self.diceSp:runAction(dice1Seq)
end

function acDbzbTab1:showGotoEff(resultNum)
    local vo=acDbzbVoApi:getAcVo()

    local function overFun()
        local cfg=acDbzbVoApi:getAcCfg("cellRList")[vo.location[1]][self.showData.location[2]]

        if cfg.rType==1 then
            self:stopEff()
        else
            self:addEff(cfg.rType)
        end
    end
    
    local eTime=0.15
    local function goFun(idx, dealyTime)
        local lightSp=G_addSp(self.cellBkg, self.allCellPosTb[idx], "ac_dbzb_select.png", {anchorCcp=ccp(0.5,0.5)})
        lightSp:setOpacity(0)
        E_fadeIn(lightSp, eTime, nil, dealyTime)
        E_fadeOut(lightSp, eTime, nil, dealyTime+eTime)
    end

    self.selectSp:setOpacity(0)

    local dealyTime=0
    local eIdx=self.showData.location[2]
    for i=resultNum,1,-1 do
        local cIdx=eIdx-i<0 and 20+eIdx-i or eIdx-i
        if cIdx==0 then
            cIdx=20
        end
        print("sdljfdlsfjsl....", eIdx, i, cIdx)
        goFun(cIdx, dealyTime)
        dealyTime=dealyTime+eTime
    end
    E_dealyFun(self.selectSp, dealyTime+eTime, overFun)
end

function acDbzbTab1:stopEff()
    -- self.selectSp:setOpacity(255)
    if self.showData then
        acDbzbVoApi:updateData(self.showData)
        FormatItem2(self.showData.reward, true, true)
    end

    if self.diceSp then
        self.diceSp:stopAllActions()
        self.diceSp:removeFromParentAndCleanup(true)
        self.diceSp = nil
    end

    if self.effMaskSp then
        self.effMaskSp:stopAllActions()
        self.effMaskSp:removeFromParentAndCleanup(true)
        self.effMaskSp = nil
    end

    if self.overEff and not tolua.isnull(self.overEff) then
        self.overEff:stopAllActions()
        self.overEff:removeFromParentAndCleanup(true)
        self.overEff=nil
    end

    self:initUI()
end

-- 道具数量提升时，所有提升的格子特效 1 lvAddR=每级提升道具数量；2两者 starAddR=对应星级提升道具数量；
function acDbzbTab1:addEff2(effType)
    local vo=acDbzbVoApi:getAcVo()
    local cfg=acDbzbVoApi:getAcCfg().cellRList[vo.location[1]]
    for k,v in pairs(cfg) do
        local pos=nil
        print("aa......", k, v.lvAddR, v.starAddR, effType)
        if v.lvAddR or (effType==2 and v.starAddR) then
            pos=self.allCellPosTb[k]
        end
        if pos then
            G_addOneEff(self.cellBkg, ccp(pos.x, pos.y), 10, "ac_dbzb_eff_d", {delay = 0.1, childNum=5,blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true})
        end
    end

    
end

-- rType=格子奖励类型（1=道具奖励（包括活动道具），2=层数-1，3=层数+1，4=获得整行道具奖励，5=获得整列道具奖励）
function acDbzbTab1:addEff(rType)
    local curSelectIdx=self.showData.location[2]
    local curPos=self.allCellPosTb[curSelectIdx]

    local function callBack()
        self:stopEff()
    end

    if rType==2 then
        self.overEff=G_addOneEff(self.cellBkg, ccp(curPos.x, curPos.y+10), 10, "ac_dbzb_eff_a", {delay = 0.1, childNum=5,blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, callBack=callBack})
    elseif rType==3 then
        self.overEff=G_addOneEff(self.cellBkg, ccp(curPos.x, curPos.y-10), 10, "ac_dbzb_eff_b", {delay = 0.1, childNum=5,blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, callBack=callBack})
    elseif rType==4 then
        if curSelectIdx<7 then
            curPos=self.allCellPosTb[4]
            self.overEff=G_addOneEff(self.cellBkg, ccp(curPos.x-40, curPos.y), 10, "ac_dbzb_eff_c", {delay = 0.1, childNum=5,blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, callBack=callBack})
        else
            curPos=self.allCellPosTb[13]
            self.overEff=G_addOneEff(self.cellBkg, ccp(curPos.x-40, curPos.y), 10, "ac_dbzb_eff_c", {delay = 0.1, childNum=5,blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, callBack=callBack})
        end
    elseif rType==5 then
        if curSelectIdx<12 then
            curPos=self.allCellPosTb[8]
            self.overEff=G_addOneEff(self.cellBkg, ccp(curPos.x, curPos.y-40), 10, "ac_dbzb_eff_c", {delay = 0.1, childNum=5,blendInfo={GL_SRC_ALPHA,GL_ONE}, rotation=90, isOne=true, callBack=callBack})
        else
            curPos=self.allCellPosTb[18]
            self.overEff=G_addOneEff(self.cellBkg, ccp(curPos.x, curPos.y+40), 10, "ac_dbzb_eff_c", {delay = 0.1, childNum=5,blendInfo={GL_SRC_ALPHA,GL_ONE}, rotation=90, isOne=true, callBack=callBack})
        end
    end

    local function callFun()
       self:stopEff()
    end
    E_dealyFun(self.overEff, 1, callFun)
end
-------------------------------------------------------------------rank


acDbzbRankDialog=newSmallDialog:new()

function acDbzbRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acDbzbRankDialog:initContent()
    local vo=acDbzbVoApi:getAcVo()
    local cfg=acDbzbVoApi:getAcCfg()
    self.rankList=self.dataTb.rank
    local myRank=self.dataTb.selfrank
    local myScore=self.dataTb.selfscore
    local isDrawed=vo.ifreward or false
    local endRank=cfg.rankList[#cfg.rankList].rank[2]
    local rankProp = FormatItem(acDbzbVoApi:getAcCfg("rankProp"))[1]

    local timeStr = activityVoApi:getActivityTimeStr(vo.et-24*3600, vo.et)
    local str=G_getLS(getlocal("ac_planegame_rank_jssj", {timeStr}), timeStr)
    local titleBkg=G_addScale9Sp(self.contentBg, ccp(20,self.conH-5), "newUI_bkg.png", CCRect(5,9,1,1), CCSizeMake(self.conW-40, 50), {anchorCcp=ccp(0,1)} )
    G_addLb(titleBkg,G_getC(titleBkg),str,G_getLS(22,18),{anchorCcp=ccp(0.5,0.5)})

    local sy=self.conH-100
    G_addLb(self.contentBg,ccp(50, sy),getlocal("ac_planegame_rank_lb1"),G_t6,{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.contentBg,ccp(300, sy),getlocal("ac_planegame_rank_lb2"),G_t6,{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.contentBg,ccp(500, sy),rankProp.name,G_t6,{anchorCcp=ccp(0.5,0.5)})

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-160-125),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(0,160)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    -- G_addInfoBtn(self.contentBg, self.layerNum, ccp(self.conW-5, self.conH-5), 3, "ac_planegame_rank_info",{anchorCcp=ccp(1,1)})

    local myRankBkg=G_addScale9Sp(self.contentBg, ccp(10,100), "acPlaneGame2_rankCellBkg.png", CCRect(516,25,1,1), CCSizeMake(self.conW-20, 58), {anchorCcp=ccp(0,0)} )
    local sy=G_getH(myRankBkg)*0.5
    
    local rankStr=(myRank and myRank>0) and myRank or getlocal("dimensionalWar_out_of_rank")
    local nameStr=playerVoApi:getPlayerName()
    local scoreNum=myScore or 0
    
    local rankSp
    if tonumber(rankStr)==1 then
        rankSp=CCSprite:createWithSpriteFrameName("top1.png")
    elseif tonumber(rankStr)==2 then
        rankSp=CCSprite:createWithSpriteFrameName("top2.png")
    elseif tonumber(rankStr)==3 then
        rankSp=CCSprite:createWithSpriteFrameName("top3.png")
    end
    if rankSp then
        rankSp:setPosition(50, sy)
        myRankBkg:addChild(rankSp,3)
    else
        if vo.myrank and vo.myrank>0 then
            G_addLb(myRankBkg,ccp(50, sy),rankStr,G_t6,{anchorCcp=ccp(0.5,0.5)})
        else
            G_addWrapLb(myRankBkg,ccp(20, sy),rankStr,G_getLS(20,16),180,{anchorCcp=ccp(0,0.5)})
        end
    end

    G_addLb(myRankBkg,ccp(300, sy),nameStr,G_t6,{anchorCcp=ccp(0.5,0.5)})
    G_addLb(myRankBkg,ccp(500, sy),scoreNum,G_t6,{anchorCcp=ccp(0.5,0.5)})

    local function showReward()
        local rankList=acDbzbVoApi:getAcCfg("rankList")
        local cellH=80*math.min(#rankList, 8)+100
        local td = acDbzbRdDialog:new()
        local dataTb={}
        local params = {width = 600, height = cellH, layerNum = self.layerNum+1, parent = self, titleStr = getlocal("ac_planegame_rankReward_title"), dataTb=dataTb, noTouch=true}
        td:init(params)
    end
    G_addSp(self.bgLayer, ccp(20, 35), "newUI_box.png", {anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=showReward, scale=1.5})
 
    local function drawFun()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acDbzbVoApi:updateData(sData.data.dbzb)
                FormatItem2(sData.data.dbzb.reward, true, true)
                self:close()
            end
        end
        socketHelper:dbzb_rankreward(callback)
    end
    local descLb=G_addLb(self.contentBg,ccp(self.conW*0.5, 80),getlocal("ac_dbzb_rank_sb", {cfg.rankLimit, rankProp.name}),G_getLS(22,18),{anchorCcp=ccp(0.5,0.5)})
    if acDbzbVoApi:isOver()==false then
        G_addLb(self.contentBg,ccp(self.conW*0.5, 35),getlocal("ac_dbzb_rank_reward"),G_getLS(22,18),{anchorCcp=ccp(0.5,0.5)})
    elseif isDrawed==true then
        G_addLb(self.contentBg,ccp(self.conW*0.5, 35),getlocal("activity_hadReward"),G_getLS(22,18),{anchorCcp=ccp(0.5,0.5)})
    elseif myRank==nil or myRank<1 then
        G_addLb(self.contentBg,ccp(self.conW*0.5, 35),getlocal("ac_dbzb_rank_reward2"),G_getLS(22,18),{anchorCcp=ccp(0.5,0.5)})
    end
    if isDrawed==false and acDbzbVoApi:isOver()==true and myRank and myRank>0 and myRank<=endRank then
        local drawBtn=G_addSp(self.bgLayer, ccp(self.conW*0.5,20), "newUI_btn5.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, callFun=drawFun})
        G_addLb(drawBtn, G_getC(drawBtn), getlocal("daily_scene_get"), 22,{anchorCcp=ccp(0.5,0.5)})
    end
end

function acDbzbRankDialog:eventHandler(handler,fn,idx,cel)
    local data = self.rankList or {}
    local cellH=60
    if fn=="numberOfCellsInTableView" then
        return #data
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.conW, cellH)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie=G_addScale9Sp(cell, ccp(10,0), "newUI_bkg6.png", CCRect(5,9,1,1), CCSizeMake(self.conW-20, cellH-2), {anchorCcp=ccp(0,0)} )
        
        local sy=G_getH(backSprie)*0.5
        
        local rankStr=idx+1
        local nameStr=data[idx+1][2]
        local scoreNum=data[idx+1][6]
        
        local rankSp
        if tonumber(rankStr)==1 then
            rankSp=CCSprite:createWithSpriteFrameName("top1.png")
        elseif tonumber(rankStr)==2 then
            rankSp=CCSprite:createWithSpriteFrameName("top2.png")
        elseif tonumber(rankStr)==3 then
            rankSp=CCSprite:createWithSpriteFrameName("top3.png")
        end
        if rankSp then
            rankSp:setPosition(50, sy)
            backSprie:addChild(rankSp,3)
        else
             local numBkg=G_addSp(cell, ccp(60, sy), "acPlaneGame2_rankNumBkg.png", {anchorCcp=ccp(0.5,0.5)})
            G_addLb(numBkg,ccp(G_getW(numBkg)*0.5, sy),rankStr,G_t6,{anchorCcp=ccp(0.5,0.5)})
        end

        G_addLb(cell,ccp(300, sy),nameStr,G_t6,{anchorCcp=ccp(0.5,0.5)})
        G_addLb(cell,ccp(500, sy),scoreNum,G_t6,{anchorCcp=ccp(0.5,0.5)})

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end


----------------------------------排行奖励预览---------------------------------
acDbzbRdDialog=newSmallDialog:new()

function acDbzbRdDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acDbzbRdDialog:initContent()
    local tvY = 15
    local tvH = self.conH-20
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW, tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(0,tvY)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.contentBg, ccp(0, tvY + tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.conW, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.contentBg, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.conW, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end


function acDbzbRdDialog:eventHandler(handler,fn,idx,cel)
    local rankList=acDbzbVoApi:getAcCfg("rankList")
    local cellH=80
    if fn=="numberOfCellsInTableView" then
        return #rankList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.conW, cellH)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie=G_addScale9Sp(cell, ccp(10,0), "newUI_bkg6.png", CCRect(5,9,1,1), CCSizeMake(self.conW-20, cellH-2), {anchorCcp=ccp(0,0)} )
        
        local sy=G_getH(backSprie)*0.5
        
        local curIdx=idx+1
        local rankTb=rankList[curIdx].rank
        local rd=rankList[curIdx].r
        
        local rankSp
        local cellStr="acPlaneGame2_rankCellBkg4.png"
        if curIdx==1 then
            rankSp=CCSprite:createWithSpriteFrameName("top1.png")
            cellStr="acPlaneGame2_rankCellBkg1.png"
        elseif curIdx==2 then
            rankSp=CCSprite:createWithSpriteFrameName("top2.png")
            cellStr="acPlaneGame2_rankCellBkg2.png"
        elseif curIdx==3 then
            rankSp=CCSprite:createWithSpriteFrameName("top3.png")
            cellStr="acPlaneGame2_rankCellBkg3.png"
        end
        local cellBkg=G_addSp(backSprie, ccp(0,0), cellStr, {anchorCcp=ccp(0,0)})
        cellBkg:setScaleX(G_getW(backSprie)/G_getW(cellBkg))
        cellBkg:setScaleY(G_getH(backSprie)/G_getH(cellBkg))

        if rankSp then
            rankSp:setPosition(50, sy)
            backSprie:addChild(rankSp,3)
        else
            G_addSp(cell, ccp(50, sy), "acPlaneGame2_rankNumBkg.png", {anchorCcp=ccp(0.5,0.5)})
            local numStr=rankTb[1].."-"..rankTb[2]
            G_addLb(cell,ccp(50, sy),numStr,G_t6,{anchorCcp=ccp(0.5,0.5)})
        end

        local rTb=FormatItem(rd, true, true)
        local iconSize = 70
        for k,v in pairs(rTb) do
            local sx=110+(k-1)*75

            local icon, iconScale = G_getItemIcon(v, 70, true, self.layerNum)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setTouchPriority(-(self.layerNum-1)*20-3)
            icon:setPosition(sx, sy)
            cell:addChild(icon,1)
            if v.type == "p" then
                G_showPropDetail2(v.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
            end
    
            local picNumsStr = GetTTFLabel("x"..v.num,20)
            picNumsStr:setAnchorPoint(ccp(1,0))
            picNumsStr:setPosition(ccp(sx+iconSize-5,sy-iconSize/2+5))
            cell:addChild(picNumsStr,2)
        end

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end