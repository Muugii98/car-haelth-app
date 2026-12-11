<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/// Админ дээр зөвхөн `parts` хүснэгтийн crud нэмэх:
/// form/grid схем (583/584 загвараас хуулж, `category_id`-г `categories` хүснэгттэй холбоно),
/// krud мөр, «Машины мэдээлэл» цэсийн дэд зүйл.
/// Зураг дээрх `parts` хүснэгт: id, category_id, name, hint, icon, positions, is_popular, sort, timestamps.
class AddPartsAdmin extends Migration
{
    private function schemaRow($id)
    {
        $row = DB::table('vb_schemas')->where('id', $id)->first();
        return $row ? json_decode($row->schema, true) : null;
    }

    private function field(array $schema, $model)
    {
        foreach ($schema['schema'] as $s) {
            if ($s['model'] === $model) {
                return $s;
            }
        }
        throw new RuntimeException("Template field not found: $model");
    }

    public function up()
    {
        if (DB::table('krud')->where('title', 'Сэлбэгүүд')->exists()) {
            return;
        }

        $form583 = $this->schemaRow(583);
        $form587 = $this->schemaRow(587);
        $grid584 = $this->schemaRow(584);
        $grid588 = $this->schemaRow(588);

        // --- Form (parts) ---
        $px = function ($tplSchema, $model) {
            return $this->field($tplSchema, $model);
        };

        $id = $px($form587, 'id');
        $categoryId = $px($form583, 'make_id');
        $categoryId['model'] = 'category_id';
        $categoryId['title'] = 'category_id';
        $categoryId['label'] = 'Ангилал';
        $categoryId['relation']['table'] = 'categories';
        $categoryId['relation']['key'] = 'id';
        $categoryId['relation']['fields'] = ['name'];
        $categoryId['relation']['sortField'] = 'id';
        $categoryId['isFkey'] = true;

        $name = $px($form583, 'name');
        $name['rules'] = [['type' => 'required', 'msg' => 'Талбарыг бөглөнө үү!']];

        $hint = $name;
        $hint['model'] = 'hint';
        $hint['title'] = 'hint';
        $hint['dbType'] = 'varchar(160)';
        $hint['label'] = 'Тайлбар';
        $hint['rules'] = [];

        $icon = $px($form587, 'icon');
        $icon['dbType'] = 'varchar(60)';

        $positions = $px($form587, 'body');
        $positions['model'] = 'positions';
        $positions['title'] = 'positions';
        $positions['formType'] = 'Text';
        $positions['label'] = 'Байрлал';

        $isPopular = $px($form587, 'status');
        $isPopular['model'] = 'is_popular';
        $isPopular['title'] = 'is_popular';
        $isPopular['label'] = 'Түгээмэл';

        $sort = $px($form587, 'sort');

        $createdAt = $px($form587, 'created_at');
        $createdAt['hidden'] = true;
        $updatedAt = $px($form587, 'updated_at');
        $updatedAt['hidden'] = true;
        $deletedAt = $px($form587, 'deleted_at');
        $deletedAt['hidden'] = true;

        $formFields = [$id, $categoryId, $name, $hint, $icon, $positions, $isPopular, $sort, $createdAt, $updatedAt, $deletedAt];
        $uiFields = [$id, $categoryId, $name, $hint, $icon, $positions, $isPopular, $sort];

        $form = $form583;
        $form['formSubName'] = 'Сэлбэгүүд';
        $form['model'] = 'parts';
        $form['schema'] = $formFields;

        $ui = $form583['ui'];
        // ui-ийн col доторх талбаруудад манай талбаруудыг тавьж, давхардсан id-г шинэчилнэ
        $inject = function (&$node) use ($uiFields) {
            if (isset($node['children']) && is_array($node['children'])) {
                foreach ($node['children'] as &$child) {
                    if (($child['type'] ?? null) === 'col') {
                        $child['children'] = $uiFields;
                    } else {
                        $inject($child);
                    }
                }
            }
        };
        $inject($ui);
        $form['ui'] = $ui;

        $formId = DB::table('vb_schemas')->insertGetId([
            'name' => 'Сэлбэгүүд',
            'type' => 'form',
            'schema' => json_encode($form, JSON_UNESCAPED_UNICODE),
        ]);

        // --- Grid (parts) ---
        $gridFields = [];

        $gid = $px($grid584, 'id');
        $gid['table'] = 'parts';
        $gridFields[] = $gid;

        $gCategory = $px($grid584, 'make_id');
        $gCategory['model'] = 'category_id';
        $gCategory['title'] = 'category_id';
        $gCategory['table'] = 'parts';
        $gCategory['label'] = 'Ангилал';
        $gCategory['relation']['table'] = 'categories';
        $gCategory['relation']['key'] = 'id';
        $gCategory['relation']['fields'] = 'name';
        $gridFields[] = $gCategory;

        $gName = $px($grid584, 'name');
        $gName['table'] = 'parts';
        $gridFields[] = $gName;

        $gHint = $gName;
        $gHint['model'] = 'hint';
        $gHint['title'] = 'hint';
        $gHint['dbType'] = 'varchar(160)';
        $gHint['label'] = 'Тайлбар';
        $gridFields[] = $gHint;

        $gIcon = $px($grid588, 'icon');
        $gIcon['table'] = 'parts';
        $gIcon['dbType'] = 'varchar(60)';
        $gridFields[] = $gIcon;

        $gPositions = $px($grid588, 'body');
        $gPositions['table'] = 'parts';
        $gPositions['model'] = 'positions';
        $gPositions['title'] = 'positions';
        $gPositions['label'] = 'Байрлал';
        $gPositions['hide'] = false;
        $gridFields[] = $gPositions;

        $gPopular = $px($grid588, 'status');
        $gPopular['table'] = 'parts';
        $gPopular['model'] = 'is_popular';
        $gPopular['title'] = 'is_popular';
        $gPopular['label'] = 'Түгээмэл';
        $gPopular['gridType'] = 'Text';
        $gridFields[] = $gPopular;

        $gSort = $px($grid588, 'sort');
        $gSort['table'] = 'parts';
        $gridFields[] = $gSort;

        $gCreated = $px($grid584, 'created_at');
        $gCreated['table'] = 'parts';
        $gridFields[] = $gCreated;

        $gUpdated = $px($grid584, 'updated_at');
        $gUpdated['table'] = 'parts';
        $gUpdated['hide'] = true;
        $gridFields[] = $gUpdated;

        $gDeleted = $px($grid584, 'deleted_at');
        $gDeleted['table'] = 'parts';
        $gDeleted['hide'] = true;
        $gridFields[] = $gDeleted;

        $grid = $grid584;
        $grid['model'] = 'parts';
        $grid['mainTable'] = 'parts';
        $grid['schema'] = $gridFields;

        $gridId = DB::table('vb_schemas')->insertGetId([
            'name' => 'Сэлбэгүүд',
            'type' => 'grid',
            'schema' => json_encode($grid, JSON_UNESCAPED_UNICODE),
        ]);

        $krudId = DB::table('krud')->insertGetId([
            'title' => 'Сэлбэгүүд',
            'form' => $formId,
            'grid' => $gridId,
            'template' => 'canvas',
        ]);

        // --- Цэс: «Машины мэдээлэл» (5f365010-...) дотор дэд зүйл нэмнэ ---
        $menuRow = DB::table('vb_schemas')->where('id', 260)->first();
        $menu = json_decode($menuRow->schema, true);
        $addChild = function (&$items) use ($krudId) {
            foreach ($items as &$item) {
                if (($item['id'] ?? null) === '5f365010-afbd-810d-5899-e40a13c5ad6a') {
                    $item['children'][] = [
                        'id' => (string) Str::uuid(),
                        'link_to' => 'crud',
                        'url' => $krudId,
                        'title' => 'Сэлбэгүүд',
                        'icon' => 'ti-settings',
                        'svg' => null,
                        'children' => [],
                    ];
                    return true;
                }
                if (!empty($item['children']) && $addChild($item['children'])) {
                    return true;
                }
            }
            return false;
        };
        if ($addChild($menu)) {
            DB::table('vb_schemas')->where('id', 260)->update([
                'schema' => json_encode($menu, JSON_UNESCAPED_UNICODE),
            ]);
        }
    }

    public function down()
    {
        // Цэсээс устгахгүй: буцаах шаардлагагүй.
    }
}
