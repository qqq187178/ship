acFlzbTab1=commonDialog:new()

function acFlzbTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acFlzbTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local vo=acFlzbVoApi:getAcVo()
    local cfg = vo.acCfg
    self.fenLanIndex = cfg.showReward-1
    self:initTableView()
    return self.bgLayer
end

function acFlzbTab1:initTableView()
    local vo=acFlzbVoApi:getAcVo()
    self.tvW=G_SW
    self.tvLen=#vo.acCfg.rewardList
    self.cellH=108
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,135), self.layerNum, CCSizeMake(self.tvW, G_SH-380-200), callFun, callFun2, self.cellH, self.tvLen)

    G_addSp(self.bgLayer,ccp(320,G_SH-422),"acFlzb_title.png",{anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=15,callFun=function()end})
    G_addLb(self.bgLayer,ccp(65,G_SH-422),getlocal("RankScene_level"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    -- G_addSp(self.bgLayer,ccp(220,G_SH-370),"ac_ryml_cell3.png",{anchorCcp=ccp(0.5,1),scaleY=0.6})
    G_addLb(self.bgLayer,ccp(212,G_SH-422),getlocal("ac_flzb_prize"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    -- G_addSp(self.bgLayer,ccp(460,G_SH-370),"ac_ryml_cell4.png",{anchorCcp=ccp(0.5,1),scaleY=0.6})
    G_addLb(self.bgLayer,ccp(480,G_SH-422),getlocal("ac_flzb_prize2"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local bottomBkgH=120
    self.bottomBkg = G_addScale9Sp(self.bgLayer, ccp(0, 25), "acFlzb_cellBkg2.png", CCRect(185,53,1,1), CCSizeMake(G_SW-30, bottomBkgH), {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=1} )
    self.bottomBkg:setOpacity(1)
    
    self:initCell()
    -- G_addWrapLb(self.bottomBkg, ccp(20, 50), getlocal("ac_flzb_lb1"), G_getLS(22,18), 100, {anchorCcp=ccp(0,0.5)})

    -- local itemW=80
    -- local rdTb=FormatItem(vo.acCfg.r2ShowList, true, true)
    -- for k,v in pairs(rdTb) do
    --     G_addItem(self.bottomBkg, self.layerNum, ccp(105+(itemW+2)*k, 10), itemW, v, {anchorCcp=ccp(0,0), touchNum=5, isShowNum=true})
    -- end
end

function acFlzbTab1:tvHandler(cell,idx,cellH)
    local vo=acFlzbVoApi:getAcVo()
    local cfg=vo.acCfg.rewardList[idx+1]
    local cellBkg = G_addScale9Sp(cell, ccp(30, cellH), "acFlzb_cellBkg.png", CCRect(50,40,1,1), CCSizeMake(581, 105), {anchorCcp=ccp(0,1)} )


    G_dayin(vo.r)
    G_dayin(vo.r[cfg.lv])
    local drawed=vo.r[cfg.lv][1]==1
    local drawed2=vo.r[cfg.lv][2]==1
    local bgCb1 = function()
        if vo.jfNum>=cfg.needScore and drawed==false then
            -- print("领取普通奖励")
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.flzb then
                    acFlzbVoApi:updateData(sData.data.flzb) 
                    FormatItem2(sData.data.flzb.reward, true, true)
                    self:updateUI()
                    G_dadian2("flzb_tab1_draw", 1)
                end
            end
            socketHelper:flzb_reward(1, cfg.lv, realSwitchSubTab)
        end
    end

    local bgCb2 = function()
        if vo.jfNum>=cfg.needScore and drawed2==false then
            if vo.rf == 0 then
                G_showTipsDialog(getlocal("backstage12013"))
                do return end
            end
            -- print("领取高级奖励")
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.flzb then
                    acFlzbVoApi:updateData(sData.data.flzb) 
                    FormatItem2(sData.data.flzb.reward, true, true)
                    self:updateUI()
                    G_dadian2("flzb_tab1_draw2", 1)
                end
            end
            socketHelper:flzb_reward(2, cfg.lv, realSwitchSubTab)
        end
    end

    G_addSp(cellBkg,ccp(-30,cellH*0.5),"acFlzb_rewardBg1.png",{anchorCcp=ccp(0,0.5),layerNum=self.layerNum,touchNum=1,callFun=bgCb1})
    G_addSp(cellBkg,ccp(G_getW(cellBkg)+30,cellH*0.5),"acFlzb_rewardBg2.png",{anchorCcp=ccp(1,0.5),layerNum=self.layerNum,touchNum=1,callFun=bgCb2})
    local itemW=80

    local rdTb=FormatItem(cfg.r, true, true)
    for k,v in pairs(rdTb) do
        local item = G_addItem(cellBkg, self.layerNum, ccp(90+(itemW+22)*(k-1), cellH*0.5), itemW, v, {anchorCcp=ccp(0,0.5), touchNum=2, isShowNum=true})
        if v.type=="p" then
            G_showPropDetail2(v.key,item,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-4)--宝箱
        end
        if drawed == true then
            G_addScale9Sp(cellBkg,ccp(130+(itemW+22)*(k-1), cellH*0.5),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(itemW,itemW),{anchorCcp=ccp(0.5,0.5),childNum=6})
            G_addSp(cellBkg,ccp(130+(itemW+22)*(k-1), cellH*0.5),"acFlzb_gou.png",{anchorCcp=ccp(0.5,0.5),childNum=6})
        end
    end
    local rdTb2=FormatItem(cfg.r2, true, true)
    for k,v in pairs(rdTb2) do
        local item = G_addItem(cellBkg, self.layerNum, ccp(362+(itemW+22)*(k-1), cellH*0.5), itemW, v, {anchorCcp=ccp(0,0.5), touchNum=2, isShowNum=true})
        if v.type=="p" then
            G_showPropDetail2(v.key,item,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-4)--宝箱
        end
        if vo.rf == 0 then
            G_addSp(cellBkg,ccp(437+(itemW+22)*(k-1), cellH*0.5+35),"acFlzb_lock2.png",{anchorCcp=ccp(0.5,0.5)})
        end
        if drawed2 == true then
            G_addScale9Sp(cellBkg,ccp(402+(itemW+22)*(k-1), cellH*0.5),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(itemW,itemW),{anchorCcp=ccp(0.5,0.5),childNum=6})
            G_addSp(cellBkg,ccp(402+(itemW+22)*(k-1), cellH*0.5),"acFlzb_gou.png",{anchorCcp=ccp(0.5,0.5),childNum=6})
        end
    end

    local rx=G_getW(cellBkg)-70
    local ry=cellH*0.5
    if vo.curLv<cfg.lv - 1 then
        -- G_addSp(cellBkg, ccp(rx, ry), "ac_ryml_lock.png", {anchorCcp=ccp(0.5,0.5)})
        G_addSp(cellBkg,ccp(35, cellH*0.5),"acFlzb_pro2.png",{anchorCcp=ccp(0.5,0),scaleY=2.5})
        G_addSp(cellBkg,ccp(35, cellH*0.5),"acFlzb_pro2.png",{anchorCcp=ccp(0.5,1),scaleY=2.5})
        G_addSp(cellBkg, ccp(35, cellH*0.5), "acFlzb_lvBkg1.png", {anchorCcp=ccp(0.5,0.5)})
        G_addLb(cellBkg, ccp(35, cellH*0.5), cfg.lv, 25, {anchorCcp=ccp(0.5,0.5)})
        G_addScale9Sp(cellBkg, ccp(-30, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_getH(cellBkg)+5), {anchorCcp=ccp(0,0), childNum=10} )
    elseif vo.jfNum>=cfg.needScore then
        if vo.curLv == cfg.lv then
            G_addSp(cellBkg,ccp(35, cellH*0.5),"acFlzb_pro1.png",{anchorCcp=ccp(0.5,0),scaleY=2.5})
            G_addSp(cellBkg,ccp(35, cellH*0.5),"acFlzb_pro2.png",{anchorCcp=ccp(0.5,1),scaleY=2.5})
        else
            G_addSp(cellBkg,ccp(35, cellH*0.5),"acFlzb_pro1.png",{anchorCcp=ccp(0.5,0),scaleY=2.5})
            G_addSp(cellBkg,ccp(35, cellH*0.5),"acFlzb_pro1.png",{anchorCcp=ccp(0.5,1),scaleY=2.5})
        end
        G_addSp(cellBkg, ccp(35, cellH*0.5), "acFlzb_lvBkg2.png", {anchorCcp=ccp(0.5,0.5)})
        G_addLb(cellBkg, ccp(35, cellH*0.5), cfg.lv, 25, {anchorCcp=ccp(0.5,0.5),fColor=ccc3(90,34,21)})
        -- local function drawFun()
        --     local function realSwitchSubTab(fn,data)
        --         local ret,sData=base:checkServerData(data)
        --         if ret==true and sData.data.flzb then
        --             acFlzbVoApi:updateData(sData.data.flzb) 
        --             FormatItem2(sData.data.flzb.reward, true, true)
        --             self:updateUI()
        --             G_dadian2("flzb_tab1_draw", 1)
        --         end
        --     end
        --     socketHelper:flzb_reward(cfg.lv, realSwitchSubTab)
        -- end
        -- G_addBtn(cellBkg, self.layerNum, ccp(rx, ry), getlocal("daily_scene_get"), "ac_common_btn17.png", "ac_common_btn18.png", drawFun, {anchorCcp=ccp(0.5,0.5), touchNum=5})
    elseif vo.jfNum<cfg.needScore and acFlzbVoApi:getBuyNum()>0 then
        G_addSp(cellBkg,ccp(35, cellH*0.5),"acFlzb_pro2.png",{anchorCcp=ccp(0.5,0),scaleY=2.5})
        G_addSp(cellBkg,ccp(35, cellH*0.5),"acFlzb_pro2.png",{anchorCcp=ccp(0.5,1),scaleY=2.5})
        G_addSp(cellBkg, ccp(35, cellH*0.5), "acFlzb_lvBkg1.png", {anchorCcp=ccp(0.5,0.5)})
        G_addLb(cellBkg, ccp(35, cellH*0.5), cfg.lv, 25, {anchorCcp=ccp(0.5,0.5)})
        G_addScale9Sp(cellBkg, ccp(-30, 0), "acFlzb_unlockBg.png", CCRect(9, 20, 2, 2), CCSizeMake(G_SW, G_getH(cellBkg)+10), {anchorCcp=ccp(0,0), childNum=10} )
        local needNum=vo.acCfg.scoreGem*(cfg.needScore-vo.jfNum)
        local function buyFun()
            local needCost=(cfg.needScore-vo.jfNum)*vo.acCfg.scoreGem
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.flzb then
                    acFlzbVoApi:updateData(sData.data.flzb) 
                    FormatItem2(sData.data.flzb.reward, true, true)
                    playerVoApi:setGems(playerVoApi:getGems()-needCost)
                    self:updateUI()
                    G_dadian2("flzb_tab1_buy", 1)
                end
            end
            local function callFun()
                socketHelper:flzb_reward(1,cfg.lv, realSwitchSubTab)
            end
            G_checkGem(needCost,getlocal("ac_flzb_lb5",{cfg.needScore-vo.jfNum,needCost}),self.layerNum,callFun)
        end
        G_addBtn(cellBkg, self.layerNum, ccp(G_getW(cellBkg)/2+15,cellH),"", "acFlzb_unlock.png", "acFlzb_unlock.png", buyFun, {anchorCcp=ccp(0.5,0.5), touchNum=5,childNum=11})
        G_addSp(cellBkg, ccp(G_getW(cellBkg)/2+15,cellH+10), "IconGold.png", {anchorCcp=ccp(0.5,0.5),childNum=12})
        G_addLb(cellBkg, ccp(G_getW(cellBkg)/2+15,cellH-10), needNum, 20, {anchorCcp=ccp(0.5,0.5),fColor=G_ColorBlack,childNum=12})
    elseif vo.jfNum<cfg.needScore and acFlzbVoApi:getBuyNum()<=0 then
        G_addSp(cellBkg,ccp(35, cellH*0.5),"acFlzb_pro2.png",{anchorCcp=ccp(0.5,0),scaleY=2.5})
        G_addSp(cellBkg,ccp(35, cellH*0.5),"acFlzb_pro2.png",{anchorCcp=ccp(0.5,1),scaleY=2.5})
        G_addSp(cellBkg, ccp(35, cellH*0.5), "acFlzb_lvBkg1.png", {anchorCcp=ccp(0.5,0.5)})
        G_addLb(cellBkg, ccp(35, cellH*0.5), cfg.lv, 25, {anchorCcp=ccp(0.5,0.5)})
        G_addScale9Sp(cellBkg, ccp(-30, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_getH(cellBkg)+5), {anchorCcp=ccp(0,0), childNum=10} )
    end
end

function acFlzbTab1:updateUI()
    local vo = acFlzbVoApi:getAcVo()
    if vo and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        -- recordPoint.y=0
        self.tv:recoverToRecordPoint(recordPoint)
    end
    if self.parent and self.parent.updatePro then
        self.parent:updatePro()
    end
end

function acFlzbTab1:initCell()
    local vo=acFlzbVoApi:getAcVo()
    local cfg=vo.acCfg.rewardList[self.fenLanIndex+1]
    local cellH=108
    G_addSp(self.bottomBkg,ccp(0,cellH*0.5),"acFlzb_rewardBg.png",{anchorCcp=ccp(0,0.5)})

    if vo.curLv >= cfg.lv then
        G_addSp(self.bottomBkg,ccp(65,50),"acFlzb_lvBkg3.png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.bottomBkg,ccp(65,50),""..cfg.lv,25,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(90,34,21)})
    else
        G_addSp(self.bottomBkg,ccp(65,50),"acFlzb_lvBkg1.png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.bottomBkg,ccp(65,50),""..self.fenLanIndex+1,25,{anchorCcp=ccp(0.5,0.5),scale=1.2})
    end
    
    
    local itemW=80
    local drawed=vo.r[cfg.lv][1]==1
    local drawed2=vo.r[cfg.lv][2]==1

    local rdTb=FormatItem(cfg.r, true, true)
    for k,v in pairs(rdTb) do
        local item = G_addItem(self.bottomBkg, self.layerNum, ccp(120+(itemW+22)*(k-1), cellH*0.5), itemW, v, {anchorCcp=ccp(0,0.5), touchNum=5, isShowNum=true})
        if v.type=="p" then
            G_showPropDetail2(v.key,item,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-4)--宝箱
        end
        if drawed == true then
            G_addScale9Sp(self.bottomBkg,ccp(160+(itemW+22)*(k-1), cellH*0.5),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(itemW,itemW),{anchorCcp=ccp(0.5,0.5),childNum=6})
            G_addSp(self.bottomBkg,ccp(160+(itemW+22)*(k-1), cellH*0.5),"acFlzb_gou.png",{anchorCcp=ccp(0.5,0.5),childNum=6})
        end
    end
    local rdTb2=FormatItem(cfg.r2, true, true)
    for k,v in pairs(rdTb2) do
        local item = G_addItem(self.bottomBkg, self.layerNum, ccp(392+(itemW+22)*(k-1), cellH*0.5), itemW, v, {anchorCcp=ccp(0,0.5), touchNum=5, isShowNum=true})
        if v.type=="p" then
            G_showPropDetail2(v.key,item,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-4)--宝箱
        end
        if vo.rf == 0 then
            G_addSp(self.bottomBkg,ccp(467+(itemW+22)*(k-1), cellH*0.5+35),"acFlzb_lock2.png",{anchorCcp=ccp(0.5,0.5)})
        end
        if drawed2 == true then
            G_addScale9Sp(self.bottomBkg,ccp(432+(itemW+22)*(k-1), cellH*0.5),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(itemW,itemW),{anchorCcp=ccp(0.5,0.5),childNum=6})
            G_addSp(self.bottomBkg,ccp(432+(itemW+22)*(k-1), cellH*0.5),"acFlzb_gou.png",{anchorCcp=ccp(0.5,0.5),childNum=6})
        end
    end
end

function acFlzbTab1:updateFenLan()
    local vo=acFlzbVoApi:getAcVo()
    local cfg = vo.acCfg
    if self.bottomBkg then
        self.bottomBkg:removeAllChildrenWithCleanup(true)
        G_addScale9Sp(self.bottomBkg, ccp(0, 0), "acFlzb_cellBkg2.png", CCRect(185,53,1,1), CCSizeMake(G_SW-30, 120), {anchorCcp=ccp(0,0), layerNum=self.layerNum, opacity=1} )
    end
    if self.fenLanIndex == nil then
        self.fenLanIndex = cfg.showReward-1
    end
    self:initCell()
end

function acFlzbTab1:tick()
    if self.tv and self.fenLanIndex then
        local vo=acFlzbVoApi:getAcVo()
        local cfg = vo.acCfg
        local recordPoint=self.tv:getRecordPoint()
        local maxIndex = math.floor(self.tvLen/cfg.showReward)
        local curIndex = math.ceil((-recordPoint.y - self.cellH)/(self.cellH*cfg.showReward))
        local newIndex = math.min(maxIndex,(maxIndex - curIndex + 1)) * cfg.showReward - 1
        if newIndex ~= self.fenLanIndex then
            self.fenLanIndex = newIndex
            self:updateFenLan()
        end
    end
end

function acFlzbTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
