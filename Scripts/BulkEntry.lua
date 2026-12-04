local tbBulkEntry = GameMain:GetMod("BulkEntry");--先注册一个新的MOD模块

function tbBulkEntry:OnBeforeInit()
    print("BulkEntry BeforeInit");
end

function tbBulkEntry:OnInit()
    print("BulkEntry Init");
end

function tbBulkEntry:OnEnter()
    print("BulkEntry Enter");
    local Event = GameMain:GetMod("_Event");
	Event:RegisterEvent(g_emEvent.SelectBuilding,
    function(evt, building, objs)
        if building == nil or building.def.Name ~= "Building_BookShelf_CangJing" then return; end
		if building ~= self.last_building then
			self.last_building = building
			self:AddBtn(evt, building, objs);
		end
	end, "BulkEntry");
end

function tbBulkEntry:AddBtn(evt, building, objs)
	building:RemoveBtnData("一键录入");
	building:AddBtnData(
		"一键录入",
		"res/Sprs/ui/icon_luru01",
		"GameMain:GetMod('BulkEntry'):OnClick(bind)",
		"快速录入并清除当前地图上的全部秘籍",
		nil
    );
end

local function Execute(building, npcid)
    xlua.private_accessible(CS.XiaWorld.ThingsData);
    local items = ThingMgr:GetThingList(g_emThingType.Item);
    if items.Count < 1 then return; end
    local npc = ThingMgr:FindThingByID(npcid);
    local isBreak = false;
    for i,item in pairs(items) do
        if item ~= nil and item.IsValid and item.IsEsoterica and item.FreeCount > 0 then
            repeat
                local exists = CS.CangJingGeMgr.Instance:CheckEso(item.EsotericaID);
                if exists then
                    world:FlyLineEffect(item.Key, building.Key, 1);
                    ThingMgr:RemoveThing(item);
                    break;
                end
                local esotericaData = CS.XiaWorld.EsotericaMgr.Instance:GetSysEsoterica(item.EsotericaID, true);
                if esotericaData == nil then break end
                local esotericaDef = CS.XiaWorld.EsotericaMgr.Instance:GetEsotericaDef(esotericaData.TID, true);
                if esotericaDef == nil then break end
                if esotericaDef.Hide == 0 then 
                    if esotericaData.Difficulty <= CS.CangJingGeMgr.Instance.GetFreeMemorySize then
                        CS.CangJingGeMgr.Instance:AddEsoterica(item.EsotericaID, npc);
                        world:FlyLineEffect(item.Key, building.Key, 1);
                        ThingMgr:RemoveThing(item);
                    else
                        isBreak = true;
                        break;
                    end
                end
            until true
        end
    end

    if isBreak then world:ShowMsgBox("藏经阁容量不足，只录入了部分秘籍。","提示") end;
end

function tbBulkEntry:OnClick(building)
    CS.Wnd_SelectNpc.Instance:Select(world:GetSelectNpcCallback(function (npcids)
        if npcids == nil or npcids.Count < 1 then return; end
        Execute(building,npcids[0]);
    end), g_emNpcRank.Disciple, 1, 1, null, null, null, null, null, false, null, false, g_emNpcRaceType.Wisdom, null, null);
end


function tbBulkEntry:OnLeave()
	print("BulkEntry Leave");
end

function tbBulkEntry:OnStep()
end