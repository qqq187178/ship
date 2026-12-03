acWyjzTab1=commonDialog:new()

function acWyjzTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acWyjzTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acWyjzTab1:initTableView()
    local vo = acWyjzVoApi:getAcVo()

    G_addLb(self.bgLayer, ccp(G_SW/2,G_SH-452), getlocal("ac_wyjz_lb1"), G_getLS(20,14), {anchorCcp=ccp(0.5,1),fColor=G_PropertyColor23})

    --tv容器
    self.tvW=G_SW
    self.cellH=260
    self.tvLen=math.ceil(#vo.acCfg.rewardList)
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,10), self.layerNum, CCSizeMake(self.tvW, G_SH - 490), callFun, callFun2, self.cellH, self.tvLen)

end

function acWyjzTab1:tvHandler(cell,idx,cellH)
    local vo = acWyjzVoApi:getAcVo()
    idx = idx + 1
    local enabled = true

    local cellBg = G_addSp(cell, ccp(G_SW/2,10), "ac_wyjz_ItemBg"..idx..".png", {anchorCcp=ccp(0.5,0)})
    G_addLb(cellBg, ccp(5,5), getlocal("ac_wyjz_lb13_"..idx), G_getLS(20,14), {anchorCcp=ccp(0,0),fColor=G_PropertyColor23})

    
    local function showReward()
        local btnStr,desStr,titleStr
        btnStr = getlocal("confirm")
        desStr = ""
        titleStr = getlocal("ac_wyjz_lb7")
        if idx == 1 then
            titleStr = getlocal("ac_wyjz_lb3")
        end
        local function getCallBack()
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acWyjzShowReward"
        local rewardS=acWyjzShowReward:new()
        rewardS:init(titleStr,desStr,btnStr,getCallBack,self.layerNum+1,idx)
    end
    G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-20, G_getH(cellBg)-50), nil, "ac_wyjz_rewardBtn.png", "ac_wyjz_rewardBtn.png", showReward, {anchorCcp=ccp(1,1),touchNum=2})

    for k, v in pairs(FormatItem(vo.acCfg.rewardList[idx].needProp,nil,true)) do
        local function showCollectInfo()
            acWyjzGiveOrReceiveDialog:showDialog(self.layerNum+1, v.key)
        end
        G_addItem(cellBg, self.layerNum, ccp(G_SW-70-(#FormatItem(vo.acCfg.rewardList[idx].needProp,nil,true)-k)*90,122), 80,v, {showNumStr=vo.p[v.key].."/"..v.num,anchorCcp=ccp(0.5,0.5),callFun=showCollectInfo,touchNum=2,isShowTip=false,isShowNum=true})
        if vo.p[v.key] < v.num then
            enabled = false
        end
    end

    local function getReward()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.wyjz then
                acWyjzVoApi:updateData(sData.data.wyjz) 
                FormatItem2(sData.data.wyjz.reward,true,true)
                self.parent:update()
            end
        end
        socketHelper:wyjz_recharge(idx,realSwitchSubTab)
        G_dadian2("ac_wyjz_getReward_"..idx,1)
    end
    G_addBtn(cellBg, self.layerNum, ccp(G_SW-30, 5), getlocal("code_gift"), "BtnOkSmall.png", "BtnOkSmall_Down.png", getReward, {enabled=enabled,anchorCcp=ccp(1,0),touchNum=2})
end

function acWyjzTab1:updateUI()
    local vo = acWyjzVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          --在此刷新
            if acWyjzTab1:checkCanRefresh() == true then
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acWyjzTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
