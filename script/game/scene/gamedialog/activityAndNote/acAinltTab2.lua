acAinltTab2=commonDialog:new()

function acAinltTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acAinltTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acAinltTab2:initTableView()
    G_addSp_noPlist(self.bgLayer, "public/allianceDomain/aD_contentBg.jpg", ccp(G_SW*0.5,0), {anchorCcp=ccp(0.5,0)})
    local sy=G_SH-295
    G_addWrapLb(self.bgLayer, ccp(G_SW*0.5, sy-25), getlocal("ac_ainlt_lb10"), G_getLS(20,16), G_SW-80, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=G_ColorEquipBlue})

    self.tvW=G_SW
    self.tvH=800
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), self.layerNum, CCSizeMake(self.tvW, sy-50), callFun, callFun2, self.tvH, 1)
end

function acAinltTab2:tvHandler(cell,idx,cellH)
    local vo=acAinltVoApi:getAcVo()
    local cfg=vo.acCfg
   

    for i=1,4 do
        self:initCard(cell, i)
    end
end

function acAinltTab2:initCard(cell, idx)
    local vo=acAinltVoApi:getAcVo()
    local cfg=vo.acCfg.taskRewardList[idx]
    local sy=self.tvH
    local posTb={ccp(G_SW*0.25, sy), ccp(G_SW*0.75, sy),
                 ccp(G_SW*0.25, sy-396), ccp(G_SW*0.75, sy-396)}
    local picTb={"aitroops_t23_2.png", "aitroops_t60_2.png", "aitroops_t61_2.png", "aitroops_t62_2.png"}
    local bkgSp=G_addSp(cell, posTb[idx], "ac_ainlt_tab2_bkg.png", {anchorCcp=ccp(0.5,1)})
    local bkgW=G_getW(bkgSp)
    local bkgH=G_getH(bkgSp)

    local taskName=getlocal("activity_chunjiepansheng_" .. cfg.type .. "_title_v2",{cfg.value1})
    local titleLb=G_addWrapLb(bkgSp, ccp(bkgW*0.5, 153), taskName, G_getLS(20,16), bkgW-50, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    local shipSp=G_addSp(bkgSp, ccp(bkgW*0.5, 300), picTb[idx], {anchorCcp=ccp(0.5,0.5), scale=1})
    if cfg.bid then
        local bcfg=vo.acCfg.buffList[cfg.bid]
        local maxNum=bcfg.buffLimit
        local lastNum=acAinltVoApi:getBuffCfg(cfg.bid).lastNum
        local buffLb=G_addWrapLb(bkgSp, ccp(bkgW*0.5, 98), getlocal("ac_ainlt_buff_desc_"..cfg.bid, {bcfg.param*100, bcfg.lv})..getlocal("ac_allianceshare_lab11",{lastNum,maxNum}), G_getLS(20,16), bkgW-2, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=G_ColorEquipBlue})
    end
    if G_getLS(1,0)==1 then
        G_addLb(bkgSp, ccp(bkgW-10,186), getlocal("ac_ainlt_lb9",{math.max(cfg.nums-vo.task[idx][2],0), cfg.nums}), G_getLS(18,14), {anchorCcp=ccp(1,0)})
    else
        G_addLb(bkgSp, ccp(bkgW*0.5,186), getlocal("ac_ainlt_lb9",{math.max(cfg.nums-vo.task[idx][2],0), cfg.nums}), G_getLS(18,14), {anchorCcp=ccp(0.5,0)})
    end
    local function gotoFun()
        G_goToDialog(cfg.type, self.layerNum+1, true)
    end
    G_addBtn(bkgSp, self.layerNum+1, ccp(bkgW*0.5, 2), getlocal("ac_lighttower_tab1_btn2"), "ac_common_btn15.png", "ac_common_btn16.png", gotoFun, {anchorCcp=ccp(0.5,0)})
    G_addLb(bkgSp, ccp(bkgW*0.5,52), getlocal("ac_ainlt_lb12").." x "..cfg.points, 18, {anchorCcp=ccp(0.5,0)})
end

function acAinltTab2:updateUI()
    local vo = acAinltVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acAinltTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
