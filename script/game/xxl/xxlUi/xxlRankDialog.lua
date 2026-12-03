xxlRankDialog=commonDialog:new()

function xxlRankDialog:new(layerNum, rankDta)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    self.rankDta=rankDta
    return nc
end

function xxlRankDialog:showDialog(layerNum)
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            xxlMag:ins():updateData(sData.data)

            local rankDta = sData.data.ranklist
            local openDialog=xxlRankDialog:new(layerNum,rankDta)
            local vd = openDialog:init("panelBg.png",true,CCSizeMake(G_SW,G_SH),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,nil,true,layerNum);
            sceneGame:addChild(vd,layerNum)
        end
    end
    socketHelper:sxrpg_getRanking(realSwitchSubTab)
end

function xxlRankDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    XXL_getLb(self.bgLayer, ccp(G_SW*0.5,G_SH-40), getlocal("ac_zjdz_tab2"), G_getLS(25,20), {anchorCcp=ccp(0.5,0.5)})
    local sx1,sx2,sx3,sx4=G_SW*0.1,G_SW*0.35,G_SW*0.62,G_SW*0.83
    local sy=G_SH-120
    local rankLb=XXL_getLb(self.bgLayer, ccp(sx1,sy), getlocal("xxl_fight_lb24"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorYellowPro})
    local nameLb=XXL_getLb(self.bgLayer, ccp(sx2,sy), getlocal("xxl_fight_lb25"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorYellowPro})
    local chapterLb=XXL_getLb(self.bgLayer, ccp(sx3,sy), getlocal("xxl_fight_lb26"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorYellowPro})
    local rdLb=XXL_getLb(self.bgLayer, ccp(sx4,sy), getlocal("xxl_fight_lb27"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorYellowPro})

    self.itemH=80
    self.tvW=G_SW
    self.tvH=G_SH-50-80-80
    local cellH=self.itemH*#self.rankDta+50
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = XXL_getTv(self.bgLayer, ccp(0,50), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, cellH, 1)

    local myRank="20+"
    for k,v in pairs(self.rankDta) do
        if v[3]==playerVoApi:getPlayerName() then
            myRank=k
        end
    end
    XXL_getLb(self.bgLayer, ccp(20,20), getlocal("xxl_fight_lb33", {myRank}), 25, {anchorCcp=ccp(0,0)})
    return self.bgLayer
end

function xxlRankDialog:tvHandler(cell,idx,cellH)
    local sx1,sx2,sx3,sx4=G_SW*0.1,G_SW*0.35,G_SW*0.62,G_SW*0.82
    for k,v in pairs(self.rankDta) do
        local sy=cellH-k*(self.itemH+2)
        local bkgSp=XXL_getScale9Sp(cell, ccp(10, sy), "xxl_p_topBkg"..(k>3 and 4 or k)..".png", CCRect(168,50,1,1), CCSizeMake(self.tvW-20,self.itemH), {anchorCcp=ccp(0,0)})

        local cy=XXL_getH(bkgSp)*0.5
        if k>3 then
            XXL_getLb(bkgSp, ccp(sx1,cy), k, 35, {anchorCcp=ccp(0.5,0.5)})
        else
            XXL_getSp(bkgSp, ccp(sx1,cy), "top"..k..".png", {anchorCcp=ccp(0.5,0.5)})
        end

        XXL_getLb(bkgSp, ccp(sx2,cy), v[3], G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
        XXL_getLb(bkgSp, ccp(sx3,cy), v[2], 22, {anchorCcp=ccp(0.5,0.5)})

        local rdIdx=0
        for m2,n2 in pairs(sxrpgCfg.section) do
            if k>=n2[1] and k<=n2[2] then
                rdIdx=m2
            end
        end
        local item=FormatItem(sxrpgCfg.rankList[rdIdx].r)[1]
        G_addItem(bkgSp, self.layerNum+1, ccp(sx4,cy), 60, item, {anchorCcp=ccp(1,0.5), touchNum=5})
        XXL_getLb(bkgSp, ccp(sx4,cy), "x"..item.num, 22, {anchorCcp=ccp(0,0.5)})
    end
end

function xxlRankDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end




