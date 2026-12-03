xxlShipSp={}

function xxlShipSp:new(vo, parent, layerNum, isShowGou, ptb)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.vo=vo
    nc.shipSp=nil

    self:init(vo, parent, layerNum, isShowGou, ptb)
    return nc
end

function xxlShipSp:init(vo, parent, layerNum, isShowGou, ptb)
    ptb = ptb or {}
    local isAllInfo=ptb.isAllInfo
    xxlExportMag:ins():addShipRes(vo.fid)
    local bkgSp=XXL_getSp(parent, ccp(0,0), vo.bkgStr, {anchorCcp=ccp(0,0)})
    self.shipSp=XXL_getSp(bkgSp, XXL_getCenterP(bkgSp, 0, 10), vo.pic, {anchorCcp=ccp(0.5,0.5)})
    self.shipSp:setScale(vo.cellW/XXL_getW(self.shipSp))
    self.bkgSp=bkgSp

    if isShowGou then
        local shipTb=xxlMag:ins():getShipTb()
        for k,v in pairs(shipTb) do
            if v and v==vo.id then
                XXL_getSp(bkgSp, ccp(25,XXL_getW(bkgSp)), "xxl_p_gou.png", {anchorCcp=ccp(0.5,0.5)})
            end
        end
    end

    local function showShipInfo()
        xxlSoliderTip:showDialog(layerNum+1, vo)
    end
    for i=1,5 do
        local sx=20+(i-1)*20
        local sy=25
        local scale=0.6
        if i<=vo.starNum then
            XXL_getSp(bkgSp, ccp(sx,sy), "StarIcon.png", {anchorCcp=ccp(0.5,0.5), scale=scale})
        else
            XXL_getSp(bkgSp, ccp(sx,sy), "starIconEmpty.png", {anchorCcp=ccp(0.5,0.5), scale=scale})
        end

        XXL_getBtn(bkgSp, layerNum, ccp(XXL_getW(bkgSp)-5,XXL_getH(bkgSp)-5), "", "xxl_p_info1.png", "xxl_p_info2.png", showShipInfo, {anchorCcp=ccp(1,1), childNum=2})
    end

    if vo.isLock==true then
        local function callFun()
            xxlSoliderTip:showDialog(layerNum+1, vo, true)
        end
        XXL_getScale9Sp(parent, ccp(0,0), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(XXL_getW(self.bkgSp), XXL_getH(self.bkgSp)), {anchorCcp=ccp(0,0), childNum=2, opacity=120, layerNum=layerNum, callFun=callFun})
    elseif isAllInfo then
        XXL_getScale9Sp(parent, ccp(0,0), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(XXL_getW(self.bkgSp), XXL_getH(self.bkgSp)), {anchorCcp=ccp(0,0), childNum=2, opacity=0, layerNum=layerNum, callFun=showShipInfo})
    end
end
